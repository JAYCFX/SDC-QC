#-----------------------------------------------------------------------
#slso0---slso13
#set qspi0_sdata_inputs  "P20_14 P22_10 P22_05"
set qspi0_sdata_inputs  "P20_14"
#set qspi0_sdata_outputs "P22_06 P22_09 P20_12"
set qspi0_sdata_outputs "P20_12"
set qspi0_sdata_slsi    "P20_13 P20_09"
#-----------------------------------------------------------------------
#slso0-slso10
#set qspi1_sdata_inputs  "P10_03 P11_09 P10_04"
set qspi1_sdata_inputs  "P10_03 P11_09"
set qspi1_sdata_outputs "P11_03 P10_01 P10_06"
set qspi1_sdata_slsi    "P11_10"
#-----------------------------------------------------------------------
#slso0-slso12
#set qspi2_sdata_inputs          "P15_05 P15_06 P34_05"
set qspi2_sdata_inputs          "P15_05 P15_06"
#set qspi2_sdata_outputs         "P34_04 P15_04 P15_07"
set qspi2_sdata_outputs         "P15_04 P15_07"
set qspi2_sdata_slsi            "P15_02 P15_01"
#-----------------------------------------------------------------------
#slso0-slso10
#set qspi3_sdata_inputs  "P02_06 P10_06 P01_06"
set qspi3_sdata_inputs  "P02_06 P10_06 P22_00"
#set qspi3_sdata_outputs "P02_05 P01_05 P10_07"
set qspi3_sdata_outputs "P02_05 P22_01"
#set qspi3_sdata_slsi    "P02_04 P01_03"  
set qspi3_sdata_slsi    "P02_04"
#-----------------------------------------------------------------------
#slso0-slso5,slso6
#set qspi4_sdata_inputs          "P22_00 P33_12"
#set qspi4_sdata_outputs         "P22_01 P33_13"
#set qspi4_sdata_slsi            "P33_10 P22_02"
#-----------------------------------------------------------------------
#slso3
#set qspi5_sdata_inputs  "P14_06"
#set qspi5_sdata_outputs "P14_05"
#set qspi5_sdata_slsi    "P15_06"  
#-----------------------------------------------------------------------
#----------#slso1 
#set qspi6_sdata_inputs  "P33_06"
#set qspi6_sdata_outputs "P33_05"
#set qspi6_sdata_slsi    "P33_03 P34_01"  
#-----------------------------------------------------------------------
#slso0,1 
#set qspi7_sdata_inputs  "P11_08"
#set qspi7_sdata_outputs "P11_13"
#set qspi7_sdata_slsi    "P11_14 P11_15"  
#-----------------------------------------------------------------------
#slso0.1  
#set qspi8_sdata_inputs  "P14_01 P23_02"
#set qspi8_sdata_outputs "P14_04 P23_03"
#set qspi8_sdata_slsi    "P14_08 P23_06"  
#-----------------------------------------------------------------------
#slso3
#set qspi9_sdata_inputs  "P11_01 P00_01"
#set qspi9_sdata_outputs "P11_00 P00_00"
#set qspi9_sdata_slsi    "P12_01 P02_11"  

proc pad_slow_delete {padlist}  {
    foreach {pad_name} $padlist {
        set pad_ref [get_attribute [get_cells u_io_ring/u_${pad_name}] ref_name]
        if { [regexp "SLOW" $pad_ref] } {
            set index [lsearch -exact $padlist $pad_name]
            if { $index != -1} {
                set padlist [lreplace $padlist $index $index]
                #puts "delete $pad_name, $index, padlist = $padlist"
            }
        } 
    }
    return $padlist
}


##slave mode--------------------------------------------------------------------------------------------------------
set sclkskew            0
set smulticycle_setup   16
set smulticycle_hold    15
#---TTL--slsimin--hold

if { ${IO_INPUT_LEVEL} == "AL" } {
	set t56                 6
	set t57                 4
	set t58                 4
	set t59                 3
} else {
	set t56                 6
	set t57                 6
	set t58                 6
	set t59                 6
}

if {$IO_OUT_DRIVE == "STRONG_MEDIUM"} {
    #####------------SM------
    set sqspi_period 160       
    set t60_min      5         
    set t60_max      35
       
} elseif {$IO_OUT_DRIVE == "MEDIUM"} {
    #####------------M------SCR?SSC?
    set sqspi_period 160  
    set t60_min      15         
    set t60_max      80
    
} else {
    #####------------SS------
    #set sqspi_period 80
    set sqspi_period ${10M_period}
    set t60_min      2 
#modify by wangshang 20260112#    set slv_out_patch 4.5
    set slv_out_patch 0
    set t60_max      [expr 24 + $slv_out_patch]
}
if {$OPT_STAGE=="post_sta"} {
if {$IO_OUT_DRIVE == "STRONG_MEDIUM" || $IO_OUT_DRIVE == "STRONG_SHARP"} {
	set qspi0_sdata_inputs           [pad_slow_delete $qspi0_sdata_inputs          ]
	set qspi0_sdata_outputs          [pad_slow_delete $qspi0_sdata_outputs         ]
	set qspi0_sdata_slsi             [pad_slow_delete $qspi0_sdata_slsi            ]
	set qspi1_sdata_inputs           [pad_slow_delete $qspi1_sdata_inputs          ]
	set qspi1_sdata_outputs          [pad_slow_delete $qspi1_sdata_outputs         ]
	set qspi1_sdata_slsi             [pad_slow_delete $qspi1_sdata_slsi            ]
	set qspi2_sdata_inputs           [pad_slow_delete $qspi2_sdata_inputs          ]
	set qspi2_sdata_outputs          [pad_slow_delete $qspi2_sdata_outputs         ]
	set qspi2_sdata_slsi             [pad_slow_delete $qspi2_sdata_slsi            ]
	set qspi3_sdata_inputs           [pad_slow_delete $qspi3_sdata_inputs          ]
	set qspi3_sdata_outputs          [pad_slow_delete $qspi3_sdata_outputs         ]
	set qspi3_sdata_slsi             [pad_slow_delete $qspi3_sdata_slsi            ]
}
}

set sinput_setup_time   $t56 
set sinput_hold_time    $t57
set slsi_hold_time      [expr $sqspi_period*0.4 + $t59]  
set slsi_setup_time     $t58 
#6+40%*80
#---AL--slsimin--hold
#set sinput_setup_time  6
#set sinput_hold_time   4
#set slsi_hold_time     3   
#set slsi_setup_time    4

set soutput_hold_time   $t60_min            
set soutput_setup_time  [expr $sqspi_period - $t60_max]   

set input_sdelay_min     [expr $sinput_hold_time] 
set input_sdelay_max     [expr $sqspi_period*0.5 - $sinput_setup_time]
set input_sdelay_slsimin [expr $slsi_hold_time]                    
set input_sdelay_slsimax [expr $sqspi_period - $slsi_setup_time]
set output_sdelay_min    [expr -$soutput_hold_time ] 
set output_sdelay_max    [expr $soutput_setup_time ]

##clock phase and polarity:CPOH =1 ,CPOL=0--------------------------------------------------------------------------------------------------------
##--------------------------------------------------------------------------------------------------------
##slave mode signal--------------------------------------------------------------------------------------------------------
#-----QSPI0------------------
set qspi_slv_io_cnst_list "
set_input_delay   input_sdelay_      qspi0_slave_clk0  qspi0_sdata_inputs   
set_output_delay  output_sdelay_     qspi0_slave_clk0  qspi0_sdata_outputs  
set_input_delay   input_sdelay_slsi  qspi0_slave_clk0  qspi0_sdata_slsi     
set_input_delay   input_sdelay_      qspi1_slave_clk0  qspi1_sdata_inputs 
set_output_delay  output_sdelay_     qspi1_slave_clk0  qspi1_sdata_outputs  
set_input_delay   input_sdelay_slsi  qspi1_slave_clk0  qspi1_sdata_slsi     
set_input_delay   input_sdelay_      qspi1_slave_clk1  qspi1_sdata_inputs   
set_output_delay  output_sdelay_     qspi1_slave_clk1  qspi1_sdata_outputs  
set_input_delay   input_sdelay_slsi  qspi1_slave_clk1  qspi1_sdata_slsi     
set_input_delay   input_sdelay_      qspi2_slave_clk0  qspi2_sdata_inputs   
set_output_delay  output_sdelay_     qspi2_slave_clk0  qspi2_sdata_outputs   
set_input_delay   input_sdelay_slsi  qspi2_slave_clk0  qspi2_sdata_slsi     
set_input_delay   input_sdelay_      qspi2_slave_clk1  qspi2_sdata_inputs   
set_output_delay  output_sdelay_     qspi2_slave_clk1  qspi2_sdata_outputs   
set_input_delay   input_sdelay_slsi  qspi2_slave_clk1  qspi2_sdata_slsi     
set_input_delay   input_sdelay_      qspi3_slave_clk0  qspi3_sdata_inputs   
set_output_delay  output_sdelay_     qspi3_slave_clk0  qspi3_sdata_outputs   
set_input_delay   input_sdelay_slsi  qspi3_slave_clk0  qspi3_sdata_slsi     
set_input_delay   input_sdelay_      qspi3_slave_clk1  qspi3_sdata_inputs   
set_output_delay  output_sdelay_     qspi3_slave_clk1  qspi3_sdata_outputs   
set_input_delay   input_sdelay_slsi  qspi3_slave_clk1  qspi3_sdata_slsi     
"
foreach {command dlyval padclk spadlist} $qspi_slv_io_cnst_list {
    puts "cmd=$command, dlymin=[subst $${dlyval}min], dlymax=[subst $${dlyval}max], clk=$padclk, pad=[subst $$spadlist], $spadlist"
    #if {[regexp "sdata_inputs" $spadlist]} {
    #    set clk_phase "-clock_fall"
    #} else {
    #    set clk_phase ""
    #}
    set dlyval_min [subst $${dlyval}min]
    set dlyval_max [subst $${dlyval}max]
    set implpadlist [subst $$spadlist]
    if { $implpadlist != ""} {
        foreach {single_pad} $implpadlist {
            if {[regexp "SLOW" [get_attribute [get_cells u_io_ring/u_${single_pad}] ref_name] ] } {
                #modify by wangshang 20260112##set patch_val_slow 8
                set patch_val_slow 0
                puts "slave slow pad found, $single_pad"
            } else {
                set patch_val_slow 0
            }
            puts "qspi_slv_io_impl dbg: $command -min [expr $dlyval_min + $patch_val_slow] -clock $padclk \[get_ports $single_pad] -add_delay"
            puts "qspi_slv_io_impl dbg: $command -max [expr $dlyval_max - $patch_val_slow] -clock $padclk \[get_ports $single_pad] -add_delay"
            eval $command -min [expr $dlyval_min + $patch_val_slow] -clock $padclk [get_ports $single_pad] -add_delay 
            eval $command -max [expr $dlyval_max - $patch_val_slow] -clock $padclk [get_ports $single_pad] -add_delay 
        }
    } else {
        puts "$spadlist is null, no io delay constrain"
    }
}


