cd [file dirname [file normalize [info script]]]
open_hw_manager
connect_hw_server
set target [get_hw_targets *210292AE3900*]
if {[llength $target] != 1} {error "Expected the connected Nexys A7"}
open_hw_target $target
set fpga [get_hw_devices -filter {PART == xc7a100t}]
if {[llength $fpga] != 1} {error "Expected one Artix-7 100T"}
current_hw_device $fpga
set_property PROGRAM.FILE [file normalize build/buttons.bit] $fpga
program_hw_devices $fpga
close_hw_manager
