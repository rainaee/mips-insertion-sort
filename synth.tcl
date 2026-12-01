set root [file dirname [file normalize [info script]]]
cd $root
read_verilog [glob rtl/*.v]
synth_design -top top -part xc7a35tcpg236-1
create_clock -period 10.000 [get_ports clk_100m]
create_generated_clock -name cpu_clk -source [get_ports clk_100m] -divide_by 2 [get_pins clk_div_reg/Q]
report_utilization -file synthesis_utilization.txt
report_timing_summary -file synthesis_timing.txt
write_checkpoint -force synthesized.dcp
