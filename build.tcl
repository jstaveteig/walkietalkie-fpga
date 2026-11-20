cd [file dirname [file normalize [info script]]]
file mkdir build
exec python -E -B assemble.py
read_verilog {
    walkieTop.v
    walkieCpu.v
    memoryMap.v
    audioIo.v
    uartTx.v
    uartRx.v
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
