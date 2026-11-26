# Recreates the Vivado project for the dual-ALU SIMD processor.
# Usage (from the repo root):
#   vivado -mode batch -source scripts/create_project.tcl
# Then open vivado_project/simd_processor.xpr in Vivado.

set root [file normalize [file join [file dirname [info script]] ..]]

create_project simd_processor [file join $root vivado_project] -part xc7a100tcsg324-1 -force

# Design sources
add_files [glob [file join $root src *.vhd]]

# Constraints (Nexys A7-100T)
add_files -fileset constrs_1 [file join $root constraints nexys_a7.xdc]

# Testbench
add_files -fileset sim_1 [file join $root tb au_tb.vhd]

set_property top simd_top [current_fileset]
set_property top AU_tb [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Project created: [file join $root vivado_project simd_processor.xpr]"
