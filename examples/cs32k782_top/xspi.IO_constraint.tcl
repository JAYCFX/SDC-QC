#set xspi_a_ch     "P11_10 P11_01 P11_09 P11_00 P11_11 P11_04 P11_14 P11_13"
set xspi_a_ch     "P02_01 P02_02 P02_03 P02_04 P02_05 P02_06 P02_07 P02_08"
#set xspi_b_ch     "P20_14 P20_13 P20_10 P20_06"
##set xspi_cs_a_ch            "P11_15 P11_2"
##set xspi_cs_b_ch            "P20_7 P20_12"

#set xspi_clk_output_port_a     "P11_06" 
set xspi_clk_output_port_a     "P10_06"
#set xspi_clk_output_port_b     "P20_08"
#temp not check clk_inv#
#set xspi_clk_output_port_a_inv "P11_3"
#set xspi_rwdsa              "P11_07"
set xspi_rwdsa              "P02_00"

##define output constraints
set flash_tsu   2
set flash_th    2
set pcboutmax   0.5
set pcboutmin   0.1

set xspi_output_delay_max [expr $flash_tsu + $pcboutmax - 0.3];##relex for hold 20261022
set xspi_output_delay_min [expr -$flash_th + $pcboutmin + 1.1];##set error change,hold must be minus 20261022;20261023 relex 1.1 for hold 

set_output_delay -clock xspi_clk_out_a -min $xspi_output_delay_min [get_ports $xspi_a_ch] -add_delay
set_output_delay -clock xspi_clk_out_a -max $xspi_output_delay_max [get_ports $xspi_a_ch] -add_delay
set_output_delay -clock xspi_clk_out_a -clock_fall -min $xspi_output_delay_min [get_ports $xspi_a_ch] -add_delay
set_output_delay -clock xspi_clk_out_a -clock_fall -max $xspi_output_delay_max [get_ports $xspi_a_ch] -add_delay
#set_output_delay -clock xspi_clk_out_b -min $xspi_output_delay_min [get_ports $xspi_b_ch] -add_delay
#set_output_delay -clock xspi_clk_out_b -max $xspi_output_delay_max [get_ports $xspi_b_ch] -add_delay
#set_multicycle_path -setup 4 -from xspi_clk -to xspi_clk_out_b -start
#set_multicycle_path -hold  3 -from xspi_clk -to xspi_clk_out_b -start

##define input constraints
set flash_tcomax    6
set flash_tcomin    1
set clock2flash     0.1
set pcbinmax        0.5
set pcbinmin        0.1

set xspi_input_delay_max [expr $flash_tcomax + $pcbinmax + $clock2flash]
set xspi_input_delay_min [expr $flash_tcomin + $pcbinmin + $clock2flash]

set_input_delay -clock xspi_clk_out_a -clock_fall -min $xspi_input_delay_min [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_clk_out_a -clock_fall -max $xspi_input_delay_max [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_clk_out_a -min $xspi_input_delay_min [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_clk_out_a -max $xspi_input_delay_max [get_ports $xspi_a_ch] -add_delay
#set_input_delay -clock xspi_clk_out_b -min $xspi_input_delay_min [get_ports $xspi_b_ch] -add_delay
#set_input_delay -clock xspi_clk_out_b -max $xspi_input_delay_max [get_ports $xspi_b_ch] -add_delay

set_multicycle_path -end -setup -fall_from xspi_clk_out_a -rise_to xspi_clk 4 ;## freq down to 25MHz change meiwc 20260929
set_multicycle_path -end -hold  -fall_from xspi_clk_out_a -rise_to xspi_clk 3 ;## freq down to 25MHz change meiwc 20260929
set_multicycle_path -end -setup -rise_from xspi_clk_out_a -rise_to xspi_clk 4 ;## freq down to 25MHz change meiwc 20260929
set_multicycle_path -end -hold  -rise_from xspi_clk_out_a -rise_to xspi_clk 3 ;## freq down to 25MHz change meiwc 20260929

#set_multicycle_path -end -setup -fall_from xspi_clk_out_b -rise_to xspi_clk 4
#set_multicycle_path -end -hold  -fall_from xspi_clk_out_b -rise_to xspi_clk 3
#set_multicycle_path -end -setup -from xspi_clk_out_b -to xspi_clk 4
#set_multicycle_path -end -hold  -from xspi_clk_out_b -to xspi_clk 3

##define DQS input constraints
# tDQSQ@15p
set dqs_tcomax 0.6
# -tQHS @15p
set dqs_tcomin -0.8

set xspi_dqs_delay_max [expr $dqs_tcomax + $pcboutmax - 0.3]
set xspi_dqs_delay_min [expr $dqs_tcomin + $pcboutmin]

set_input_delay -clock xspi_dqs -clock_fall -min $xspi_dqs_delay_min [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_dqs -clock_fall -max $xspi_dqs_delay_max [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_dqs -min $xspi_dqs_delay_min [get_ports $xspi_a_ch] -add_delay
set_input_delay -clock xspi_dqs -max $xspi_dqs_delay_max [get_ports $xspi_a_ch] -add_delay

##skew timing 20261009
set_multicycle_path 0  -from xspi_dqs -through [get_ports $xspi_a_ch] -to xspi_dqs  -setup
#set_multicycle_path -1 -from xspi_dqs -through [get_ports $xspi_a_ch] -to xspi_dqs  -hold

set_false_path -rise_from xspi_dqs -through [get_ports $xspi_a_ch] -fall_to xspi_dqs
set_false_path -fall_from xspi_dqs -through [get_ports $xspi_a_ch] -rise_to xspi_dqs

##chengzc 20261010
set_false_path -from [get_clocks xspi_dqs] -through [get_ports $xspi_a_ch] -to [get_clocks xspi_dqs]  -hold


