set period_50mhz              ${50M_period} 
set period_jtag               ${20M_period}
#set period_swd                30.3 
set period_swd                ${50M_period};#wangshang add on 20260123  
#set period_swd_scr           ${10M_period} 
#set period_312p5mhz           3.2

#JTAG PIN
#set jtag_tck    "TCK_SWCLK"
set JTAG_INPUT  "P21_06_TDI TMS_SWDIO"
set JTAG_OUTPUT "P21_07_TDO"
#create_clock -name clk_swclktck     -period ${period_50mhz}    [get_ports ${jtag_tck}] -add

set t6_SR  6
set t7_SR  6
set t8_CC  3
set jtag_out_patch 18.5
set t8_CC_patch [expr $t8_CC + $jtag_out_patch]
set t18_CC 2

set jtag_input_setup $t6_SR
set jtag_input_hold  $t7_SR
set jtag_input_max_delay  [expr $period_jtag - $jtag_input_setup]
set jtag_input_min_delay  $jtag_input_hold

set jtag_output_setup [expr $period_jtag - $t8_CC_patch]
set jtag_output_hold  $t18_CC

set jtag_output_max_delay $jtag_output_setup
set jtag_output_min_delay [expr 0 - $jtag_output_hold]

set_input_delay  -clock clk_swclktck_jtag -max $jtag_input_max_delay [get_ports $JTAG_INPUT] -add
set_input_delay  -clock clk_swclktck_jtag -min $jtag_input_min_delay [get_ports $JTAG_INPUT] -add
set_output_delay -clock clk_swclktck_jtag -max $jtag_output_max_delay [get_ports $JTAG_OUTPUT] -add -clock_fall
set_output_delay -clock clk_swclktck_jtag -min $jtag_output_min_delay [get_ports $JTAG_OUTPUT] -add -clock_fall

#SWD PIN
#set swdclk     "TCK_SWCLK"
set SWD_INPUT  "TMS_SWDIO"
set SWD_OUTPUT "TMS_SWDIO"
#create_clock -name clk_swclktck0     -period ${period_50mhz}    [get_ports ${swdclk}] -add

#set swd_input_setup  4
#set swd_input_setup_patch 0.5
set swd_input_setup_patch 0;#wangshang add on 20260123
set swd_input_setup  [expr 5 + $swd_input_setup_patch]
#set swd_input_hold   2
set swd_input_hold_patch 0.5
set swd_input_hold   [expr 1 + $swd_input_hold_patch]
###Below TBD
#set swd_output_setup 4 
set swd_output_setup  8
#set swd_output_hold  4
set swd_output_hold   0

set swd_input_max_delay  [expr $period_swd - $swd_input_setup]
set swd_input_min_delay  $swd_input_hold
set swd_output_max_delay $swd_output_setup
set swd_output_min_delay [expr 0 - $swd_output_hold]

set_input_delay  -clock clk_swclktck_swd -max $swd_input_max_delay [get_ports $SWD_INPUT] -add
set_input_delay  -clock clk_swclktck_swd -min $swd_input_min_delay [get_ports $SWD_INPUT] -add
set_output_delay -clock clk_swclktck_swd -min $swd_output_min_delay [get_ports $SWD_OUTPUT] -add 
set_output_delay -clock clk_swclktck_swd -max $swd_output_max_delay [get_ports $SWD_OUTPUT] -add 


##SCR SWD PIN
#set SCR_SWD0_INPUT  "P33_03"
#set SCR_SWD0_OUTPUT "P33_03"
#
#set SCR_SWD1_INPUT  "P33_07"
#set SCR_SWD1_OUTPUT "P33_07"
#
#set scr_swd_input_setup  16
#set scr_swd_input_hold   16
###Below TBD
#set scr_swd_output_setup [expr $period_swd_scr - 70] 
#set scr_swd_output_hold  2
#
#set scr_swd_input_max_delay  [expr $period_swd_scr - $scr_swd_input_setup]
#set scr_swd_input_min_delay  $scr_swd_input_hold
#set scr_swd_output_max_delay $scr_swd_output_setup
#set scr_swd_output_min_delay [expr 0 - $scr_swd_output_hold]
#
#set_input_delay  -clock swclk0_scr -max $scr_swd_input_max_delay  [get_ports $SCR_SWD0_INPUT] -add
#set_input_delay  -clock swclk0_scr -min $scr_swd_input_min_delay  [get_ports $SCR_SWD0_INPUT] -add
#set_output_delay -clock swclk0_scr -min $scr_swd_output_min_delay [get_ports $SCR_SWD0_OUTPUT] -add 
#set_output_delay -clock swclk0_scr -max $scr_swd_output_max_delay [get_ports $SCR_SWD0_OUTPUT] -add 
#
#set_input_delay  -clock swclk1_scr -max $scr_swd_input_max_delay  [get_ports $SCR_SWD1_INPUT] -add
#set_input_delay  -clock swclk1_scr -min $scr_swd_input_min_delay  [get_ports $SCR_SWD1_INPUT] -add
#set_output_delay -clock swclk1_scr -min $scr_swd_output_min_delay [get_ports $SCR_SWD1_OUTPUT] -add 
#set_output_delay -clock swclk1_scr -max $scr_swd_output_max_delay [get_ports $SCR_SWD1_OUTPUT] -add 




