### R-SN check
if {[info exists synopsys_program_name] && $synopsys_program_name == "fc_shell"} {
     set_disable_timing [get_cells -hier u_IDEL_RS_DFF] -from R -to SN
} else {
     set_disable_timing [get_cells -hier u_IDEL_RS_DFF] -from R -to SN
}

### incr constraints for top func
set_false_path -to [get_cells -hier *SYNCREG0*]
set_false_path -from [all_inputs] -to [all_outputs]


##
set_false_path -to [get_pins -of [get_cells -hier *RSTN_SYNCREG1_reg*] -filter "full_name=~*R"]

set_disable_clock_gating_check [get_cells u_ana/u_vref_sel/u_backup_ref_div/u_odd_div_clk/u_IDEL_Or2]
set_disable_clock_gating_check [get_cells u_ana/u_vref_sel/u_backup_ref_div/u_clk/u_IDEL_Or2]

####
####remove qspi lvds mode
####

set_multicycle_path -setup	2 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_ram_pll0]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_ram_pll0]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_flash_pll0]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_flash_pll0]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_peri_pll0]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_pll0] -to [get_clocks clk_bus_peri_pll0]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_ram_backup]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_ram_backup]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_flash_backup]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_flash_backup]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_peri_backup]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_backup] -to [get_clocks clk_bus_peri_backup]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_ram_osc]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_ram_osc]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_flash_osc]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_flash_osc]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_peri_osc]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_osc] -to [get_clocks clk_bus_peri_osc]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_ram_sysclk]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_ram_sysclk]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_flash_sysclk]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_flash_sysclk]
set_multicycle_path -setup	2 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_peri_sysclk]
set_multicycle_path -hold	1 -from [get_clocks clk_cluster_sysclk] -to [get_clocks clk_bus_peri_sysclk]

####cpu inside ;  name error
#set_multicycle_path -setup	2   -thr u_cpu_cl*_wrapper/u_HIRZER_cl*/u_gov/u_gov_slice/evento_o_reg/Q -start
#set_multicycle_path -hold	1   -thr u_cpu_cl*_wrapper/u_HIRZER_cl*/u_gov/u_gov_slice/evento_o_reg/Q -start

set_multicycle_path -setup	2   -thr u_cpuss/u_cpu_cl*_wrapper_spt/u_HIRZER_cl*/u_gov/u_gov_slice/evento_o_reg/Q -start
set_multicycle_path -hold	1   -thr u_cpuss/u_cpu_cl*_wrapper_spt/u_HIRZER_cl*/u_gov/u_gov_slice/evento_o_reg/Q -start
###disable trng loop
set n01_cell [get_cells -hier *OSR_DONTTOUCH_n01*]
foreach_in_collection item $n01_cell {
    set_disable_timing [get_pins -of_object $item -filter "name==Z"]
}
set n1_cell [get_cells -hier *OSR_DONTTOUCH_n1*]
foreach_in_collection item $n1_cell {
    set_disable_timing [get_pins -of_object $item -filter "name==Z"]
}

##HSM IORST syn release
#k78x add if-else
if {[info exists synopsys_program_name] && $synopsys_program_name == "dc_shell"} {
    
} else {
     set_false_path -to [get_pins u_perh_gtm_top/u_hsm/u_hsm_scu/u2_resetn_sync/RSTN_SYNCREG0_reg/R]
     set_false_path -to [get_pins u_perh_gtm_top/u_hsm/u_hsm_scu/u2_resetn_sync/RSTN_SYNCREG1_reg/R]
}

set_disable_timing [get_cells u_sysctrl/u_rcu_dig_top/u_rcu_regfile/u_RS_DFF_CELL_ESR1_PC1_*/u_IDEL_RS_DFF] -from R -to SN

##20260317 added by wangming due static reg confirmed with luoyf
set_false_path -thr [get_cells -hier para_reg* -filter "full_name =~ *eclk*"]

#set_false_path -thr u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk1_tmp_div/odddiv_clk_n_reg/Q* -to P32_04

 set clks "clk_osc clk_sys_pad clk_70k clk_backup clk_pll0 clk_pll1 clk_pll2  clk_bus_peri_pll0  clk_bus_peri_backup clk_bus_peri_osc clk_bus_peri_sysclk clk_lin_pll1 clk_bus_peri_backup  clk_bus_peri_osc clk_bus_peri_sysclk  clk_canfd_pll1  clk_canfd_backup  clk_canfd_osc  clk_canfd_sysclk clk_debug_trace_backup clk_debug_trace_pll0 clk_debug_trace_sysclk clk_gtm_pll2  clk_gtm_backup clk_gtm_osc clk_gtm_sysclk"
foreach clk $clks {
      foreach cap_clk [lreplace $clks [lsearch $clks $clk] [lsearch $clks $clk]] {
             set_false_path -from [get_clocks $clk] -thr u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk1_tmp_div/divider_cnt_p_reg*/Q -to [get_clocks $cap_clk]
             set_false_path -from [get_clocks $clk] -thr u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk0_clock_div/divider_cnt_p_reg*/Q -to [get_clocks $cap_clk]
   }
}

set_disable_clock_gating_check [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk*_tmp_div/u_odd_div_clk/u_IDEL_Or2]
set_disable_clock_gating_check [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk*_tmp_div/u_clk/u_IDEL_Or2]
set_disable_clock_gating_check [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk0_clock_div/u_odd_div_clk/u_IDEL_Or2]
set_disable_clock_gating_check [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk0_clock_div/u_clk/u_IDEL_Or2]

set_disable_clock_gating_check [get_cells u_sysctrl/u_ccu_dig_top/u*_testbox/u_IDEL_Mux]

set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_perhss/mcanh_data_des_reg*]

set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_cpuss/*reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_gtm/data_des_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_gtm/gtm_div_req_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_perhss/*reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/nic_sys_div_sync_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/nic_sys_req_dly_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/lpdiv_sync_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/lpdiv_req_sync_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk*div_para_sync/*data_out_des_reg*]
set_false_path -from [get_clocks clk_bus_peri_*] -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_eclk/u_eclk*div_para_sync/u_sync_pulse/signal_pulse_*_reg]


set_false_path -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clk_mon/u_*_clr/async_pulse_ack_sync1_reg]
set_false_path -to [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clk_mon/u_*_clr/async_pulse_req_sync1_reg]



####sense
#set_sense -stop_propagation -clocks spi_sclk* [get_pins u_perh_gtm_top/u_perh/u_perh*_top/u_qspi*/u_qspi_top/u_tr_block/u_scan_ssclk/u_IDEL_Mux2x1/A]
#set_sense -stop_propagation -clocks swclk*_scr* [get_pins u_perh_gtm_top/u_perh/u_perh*_top/u_qspi*/u_qspi_top/u_tr_block/u_scan_ssclk/u_IDEL_Mux2x1/A]
set_sense -stop_propagation -clocks qspi*_master_clk* [get_pins u_io_ring/u_P*/CA]

 
#set_false_path  -from [get_clocks qspi*_master_clk*]  -to [get_pins u_perh_gtm_top/u_perh/u_perh*/u_qspi_top/u_tr_block/u_slsi_sync/SYNCREG0_reg_0_/D]

set_false_path  -from [get_clocks qspi*_master_clk*] -to [get_pins u_perh_gtm_top/u_perh/u_perh*/u_qspi*/u_qspi_top/u_tr_block/u_slsi_sync/SYNCREG0_reg_0_/D]

set_false_path  -from [get_pins u_perh_gtm_top/u_perh/u_perh*_top/u_qspi*/u_qspi_top/u_tr_block/rgf_ms_sync_reg_*_/CK] -to  [get_clocks qspi*_master_clk*]

#set_false_path  -from [get_clocks spi_sclk*] -thr [get_pins u_perh_gtm_top/u_perh/qspi*_slsi*]



set_false_path  -from [get_clocks qspi*_master_clk0*] -thr [get_pins u_iomux/qspi*_slsi*]
set_false_path  -from [get_clocks qspi*_slave_clk*] -thr [get_pins u_perh_gtm_top/u_perh/u_perh*_top/qspi*_sdata_hiz_en]
set_false_path  -from [get_clocks qspi*_slave_clk*] -thr [get_pins u_perh_gtm_top/u_perh/qspi*_slsi*] -thr [get_pins u_perh_gtm_top/u_perh/qspi*_mrst]
###comfirmed by luoyf/xuyk on 261222
#set_false_path  -from [get_pins u_perh_gtm_top/u_perh/u_perh*_top/u_qspi_*/u_qspi_top/u_tr_block/u_sclk0_buf/u_IDEL_Buf/Y] -to [get_clocks qspi*_master_clk*]
set_false_path  -from [get_clocks qspi*_clk*_out_internal_pll*_inv] -to [get_clocks qspi*_master_clk*]

####qspi multicycle
set qspi_clk_src12_mux_src "pll1 pll2"
foreach src ${qspi_clk_src12_mux_src} {
    if {[string match "*pll1*" $src]} {
        set multicycle_setup 8
        set multicycle_hold  7
    } elseif {[string match "*pll2*" $src]} {
        set multicycle_setup 10
        set multicycle_hold  9
    } elseif {[string match "*backup*" $src]} {
        set multicycle_setup 5
        set multicycle_hold  4
    }


set_multicycle_path -setup $multicycle_setup -from [get_clocks clk_qspi_$src] -to [get_clocks qspi*_master_clk*_${src}*] -start
set_multicycle_path -hold  $multicycle_hold  -from [get_clocks clk_qspi_$src] -to [get_clocks qspi*_master_clk*_${src}*] -start

set_multicycle_path -setup $multicycle_setup -to [get_clocks clk_qspi_$src] -from [get_clocks qspi*_master_clk*_${src}*] -end
set_multicycle_path -hold  $multicycle_hold  -to [get_clocks clk_qspi_$src] -from [get_clocks qspi*_master_clk*_${src}*] -end
}





###dasdc
set_false_path -thr [get_pins ${PERHSS_TOP_HIER}u_perh2_top/u_csa_adc_block/sd*_gain_cal_err_*] -to [get_cells ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig?_ctrl*/u_dsadcdig_alarm/rf_sd_gain_cal_err_reg]
set_false_path -thr [get_pins ${PERHSS_TOP_HIER}u_perh2_top/u_csa_adc_block/sd*_gain_cal_err_*] -to [get_cells ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig?_ctrl*/u_dsadcdig_alarm/rf_sd_gain_cal_err_reg]
set_false_path -thr [get_pins ${PERHSS_TOP_HIER}u_perh2_top/u_csa_adc_block/sd*_gain_cor_err_*] -to [get_cells ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig?_ctrl*/u_dsadcdig_alarm/rf_sd_gain_cor_err_reg]
set_false_path -thr [get_pins ${PERHSS_TOP_HIER}u_perh2_top/u_csa_adc_block/sd*_gain_cor_err_*] -to [get_cells ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig?_ctrl*/u_dsadcdig_alarm/rf_sd_gain_cor_err_reg]


###sense
set_sense -stop_propagation -clocks clk_pll1 [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/u_IDEL_ADC0_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_backup [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/u_IDEL_ADC0_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_pll1 [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/CLK_DIV_GEN_*__u_IDEL_ADC_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_backup [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/CLK_DIV_GEN_*__u_IDEL_ADC_EXTCLK_MUX/u_IDEL_Mux/B]

set_sense -stop_propagation -clocks clk_osc [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/u_IDEL_ADC0_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_sys_pad [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/u_IDEL_ADC0_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_osc [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/CLK_DIV_GEN_*__u_IDEL_ADC_EXTCLK_MUX/u_IDEL_Mux/B]
set_sense -stop_propagation -clocks clk_sys_pad [get_pins ${PERHSS_TOP_HIER}${VADC_HIER}u_vadcdig_crg/CLK_DIV_GEN_*__u_IDEL_ADC_EXTCLK_MUX/u_IDEL_Mux/B]

set_false_path -thr [get_pins u_io_ring/u_*/IEN]
set_false_path -thr [get_pins u_iomux/monitor_dout*]


set_disable_timing [get_cells u_perh_gtm_top/u_perh/u_perh0_top/u_apb0_top_wrapper/u_apb0_top/u_gpio_dig_top/u_p*_regfile/u_iocr*_reg_*/u_IDEL_RS_DFF] -from R -to SN 
 
set_disable_clock_gating_check [get_cells u_perh_gtm_top/u_perh/u_perh2_top/u_dsadcdig_wrapper/u_dsadcdig_top/u_dsadcdig*_ctrl*/u_dsadcdig_timestamp/clock_div_ts/u_odd_div_clk/u_IDEL_Or2]
set_disable_clock_gating_check [get_cells u_perh_gtm_top/u_perh/u_perh2_top/u_dsadcdig_wrapper/u_dsadcdig_top/u_dsadcdig*_ctrl*/u_dsadcdig_timestamp/clock_div_ts/u_clk/u_IDEL_Or2]

set_false_path -from u_perh_gtm_top/u_perh/u_perh2_top/u_dsadcdig_wrapper/u_dsadcdig_top/u_dsadcdig*_ctrl*/u_clk_control/clk_divm_inst/u_CLKBUF/u_IDEL_Buf/Y

###flash
set_multicycle_path -setup 4 -start -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_flash/u_*f*/*u_GF40lpesf3h_eflash*Kx72*/DOUT
set_multicycle_path -hold 3 -start -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_flash/u_*f*/*u_GF40lpesf3h_eflash*Kx72*/DOUT
set_multicycle_path -setup 4 -start -thr  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_flash/u_*f*/*u_GF40lpesf3h_eflash*Kx288*/DOUT
set_multicycle_path -hold 3 -start  -thr  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_flash/u_*f*/*u_GF40lpesf3h_eflash*Kx288*/DOUT


set_false_path -from [get_clocks clk_bus_flash_*] -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/GEN_AHB_ASYNC_BRIDGE_u_ahb_async_bridge/* -to [get_clocks clk_bus_peri_*]
set_false_path -from [get_clocks  clk_bus_peri_*] -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/GEN_AHB_ASYNC_BRIDGE_u_ahb_async_bridge/* -to [get_clocks clk_bus_flash_*]
###confirmed by luoyf on 261222; delete
#set_false_path -from [get_clocks  clk_bus_ram_*]  -thr u_uncore_top/u_uncore_ram/u_fdma/GEN_AHB_ASYNC_BRIDGE_u_ahb_async_bridge/*  -to [get_clocks clk_bus_peri_*]
#set_false_path -from [get_clocks  clk_bus_peri_*]  -thr u_uncore_top/u_uncore_ram/u_fdma/GEN_AHB_ASYNC_BRIDGE_u_ahb_async_bridge/*  -to [get_clocks clk_bus_ram_*]
set_false_path  -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/ucfg_*reg*/Q*	
set_false_path  -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/vcfg_*reg*/Q*	
set_false_path  -thr u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/bootsel*/Q*	
set_false_path  -thr u_cpuss/u_uncore_flash/u_overlay_wrapper/u_ovly_top*/u_ovly_cfg/crd*_w*_reg*/Q*	
set_false_path  -thr u_cpuss/u_uncore_flash/u_overlay_wrapper/u_ovly_top*/u_ovly_cfg/crd_en*_reg*/Q*	


set_false_path  -thr  u_cpuss/u_uncore_ram_top/u_uncore_ram_prv/u_uncore_ram_cfg_top/u_uncore_ram_cfg_rgf/rgf_overlay_sel*reg*/Q*
set_false_path  -thr  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_pinmux/u_pf*/gen_flash_rd_comb*MUX2X1_flash_rd_comb/u_IDEL_Mux/A
set_false_path  -thr  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_pinmux/u_df*/gen_flash_rd_comb*MUX2X1_flash_rd_comb/u_IDEL_Mux/A


###GTM
set_disable_clock_gating_check  [get_cells u_dftctrl/u_tcu_top/u_ait_trig/clock_div_tcu_ate/u_odd_div_clk/u_IDEL_Or2]
set_disable_clock_gating_check  [get_cells u_dftctrl/u_tcu_top/u_ait_trig/clock_div_tcu_ate/u_clk/u_IDEL_Or2]
#set_false_path -through u_dftctrl/u_tcu_top/u_tcu_cdc/tcu2cpuss_lbist_mode_reg/Q -through u_cpuss/u_cpuss_Wrapper_inst/*/cfo
set_false_path -through u_perh_gtm_top/u_gtm/u_gtm_ip_v4120/gtm_core_i/gtm_ctl_i/reg_i/aei_cls_div_reg_reg*/Q



## incr constraints for top func
if {[info exists synopsys_program_name] && $synopsys_program_name == "pt_shell" } {
set_disable_clock_gating_check [get_cells -hier * -filter "ref_name !~ *DFF* && ref_name !~ *ICG* && ref_name =~ *A9T*"];#false clock gating check
set_false_path -to [get_cells -hier * -filter "ref_name !~ *DFF* && ref_name !~ *ICG* && ref_name =~ *A9T*"];#false clock gating check
} else {
}

#2025111 added by wangming
set_disable_timing -from R -to SN [get_cells -hier * -filter "ref_name =~ *DFF*SRPQ*"]

