set root [file normalize [file join [file dirname [info script]] ..]]
create_project proje2 $root/vivado/proje2 -part xc7a35tcpg236-1 -force
add_files [glob $root/rtl/*.sv]
add_files $root/tb/all_instructions.hex
add_files -fileset constrs_1 $root/constraints/dual_alu_cpu.xdc
add_files -fileset sim_1 [glob $root/tb/*.sv $root/tb/*.hex]
set_property top dual_alu_cpu [current_fileset]
set_property top tb_pipeline [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

launch_runs synth_1 -jobs 4
wait_on_run synth_1
open_run synth_1
file mkdir $root/reports
report_utilization -file $root/reports/utilization.rpt
report_timing_summary -file $root/reports/timing_summary.rpt
close_project

create_project proje1 $root/vivado/proje1 -part xc7a35tcpg236-1 -force
add_files [glob $root/project1/rtl/*.sv]
add_files $root/project1/tb/all_instructions.hex
add_files -fileset constrs_1 $root/constraints/dual_alu_cpu.xdc
add_files -fileset sim_1 [glob $root/project1/tb/*.sv $root/project1/tb/*.hex]
set_property top dual_alu_cpu [current_fileset]
set_property top tb_dual_alu [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
open_run synth_1
report_utilization -file $root/reports/project1_utilization.rpt
report_timing_summary -file $root/reports/project1_timing_summary.rpt
