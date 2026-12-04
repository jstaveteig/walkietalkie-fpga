cd [file dirname [file normalize [info script]]]
set action [lindex $argv 0]
if {$action eq "program" || $action eq "flash"} {
    open_hw_manager
    connect_hw_server
    set target [get_hw_targets *210292AE3900*]
    if {[llength $target] != 1} {error "Expected the connected Nexys A7"}
    open_hw_target $target
    set fpga [get_hw_devices -filter {PART == xc7a100t}]
    if {[llength $fpga] != 1} {error "Expected one Artix-7 100T"}
    current_hw_device $fpga
    if {$action eq "flash"} {
        write_cfgmem -force -format mcs -size 16 -interface SPIx1 -loadbit [list up 0x0 [file normalize build/buttons.bit]] build/buttons.mcs
        set flashPart [lindex [get_cfgmem_parts -filter {NAME == "s25fl128sxxxxxx0-spi-x1_x2_x4"}] 0]
        create_hw_cfgmem -hw_device $fpga -mem_dev $flashPart
        set flashMemory [get_property PROGRAM.HW_CFGMEM $fpga]
        set_property PROGRAM.FILES [list [file normalize build/buttons.mcs]] $flashMemory
        set_property PROGRAM.BLANK_CHECK 0 $flashMemory
        set_property PROGRAM.ERASE 1 $flashMemory
        set_property PROGRAM.CFG_PROGRAM 1 $flashMemory
        set_property PROGRAM.VERIFY 1 $flashMemory
        create_hw_bitstream -hw_device $fpga [get_property PROGRAM.HW_CFGMEM_BITFILE $fpga]
        program_hw_devices $fpga
        program_hw_cfgmem $flashMemory
        puts "FLASH_PROGRAM_VERIFIED"
        boot_hw_device -timeout 30 $fpga
        refresh_hw_device $fpga
        puts "BOOT_CONFIG [get_property REGISTER.CONFIG_STATUS $fpga]"
    } else {
        set_property PROGRAM.FILE [file normalize build/buttons.bit] $fpga
        program_hw_devices $fpga
    }
    close_hw_manager
    exit
}
if {$action ne "" && $action ne "build"} {error "Use build, program, or flash"}
file mkdir build
exec python -E -B assemble.py
read_verilog {
    walkieTop.v
    memoryMap.v
    audioIo.v
    uart.v
    cpu/processor.v
    cpu/RAM.v
    cpu/ROM.v
    cpu/regfile/regfile.v
    cpu/regfile/reg32bit.v
    cpu/regfile/dffe_ref.v
    cpu/regfile/decoder32.v
    cpu/regfile/triStateBuffer.v
    cpu/alu-js/alu.v
    cpu/alu-js/add_sub.v
    cpu/alu-js/and.v
    cpu/alu-js/or.v
    cpu/alu-js/ALUxor.v
    cpu/alu-js/barrelShifter.v
    cpu/alu-js/fullAdder.v
    cpu/alu-js/look_ahead_4bit.v
    cpu/alu-js/look_ahead_8bit.v
    cpu/alu-js/mux2to1.v
    cpu/alu-js/mux2to1_32.v
    cpu/alu-js/mux_32_32.v
    cpu/alu-js/multdiv/multdiv.v
    cpu/alu-js/multdiv/mult.v
    cpu/alu-js/multdiv/div.v
    cpu/alu-js/multdiv/adder64.v
    cpu/alu-js/multdiv/carrysave3to2.v
    cpu/alu-js/multdiv/look_ahead_8bit_abstract.v
    cpu/alu-js/multdiv/muxBoothDecoder.v
}
read_xdc nexysA7.xdc
synth_design -top walkieTop -part xc7a100tcsg324-1
set_property ASYNC_REG TRUE [get_cells -hier -filter {NAME =~ *buttonsFirst_reg* || NAME =~ *buttonsSynced_reg*}]
opt_design
place_design
route_design
report_timing_summary -file build/timing.rpt
report_utilization -file build/utilization.rpt
report_drc -file build/drc.rpt
set setupPath [get_timing_paths -delay_type max -max_paths 1]
set holdPath [get_timing_paths -delay_type min -max_paths 1]
if {[llength $setupPath] == 0 || [llength $holdPath] == 0} {
    error "Missing timing paths"
}
if {[get_property SLACK $setupPath] < 0 || [get_property SLACK $holdPath] < 0} {
    error "Timing failed"
}
write_bitstream -force build/buttons.bit
