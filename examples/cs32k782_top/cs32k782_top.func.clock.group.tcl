set_clock_groups -asynchronous -name top_clk_ASY \
	-group {clk_70k} \
	-group {*backup*} \
	-group {*osc*} \
	-group {*sysclk* clk_sys_pad} \
	-group {*pll0*} \
	-group {*pll1*} \
	-group {*pll2* xspi_clk*} \
	-group {clk_swclktck_jtag} \
	-group {clk_swclktck_swd} \
	-group {SD0_ECLK_A} \
	-group {SD0_ECLK_B} \
	-group {qspi0_slave_clk0} \
	-group {qspi1_slave_clk0} \
	-group {qspi1_slave_clk1} \
	-group {qspi2_slave_clk0} \
	-group {qspi2_slave_clk1} \
	-group {qspi3_slave_clk0} \
	-group {qspi3_slave_clk1} \
	-group {xspi_dqs} \
    -group {swclk_aon} \
	-group {i2s0_scka} \
	-group {i2s0_sckb} \
	-group {i2s1_scka} \
	-group {i2s1_sckb} \
	-group {i2s2_scka} \
	-group {i2s2_sckb} \
	-group {i2s3_scka} \
    -group {trng_ro_out_0} \
    -group {trng_ro_out_1} \
    -group {trng_ro_out_2} \
    -group {trng_ro_out_3} 
###trng_ro_out_* is async clk group, comfirmed by luoyf on 261223

set_clock_groups -logically_exclusive -name backup_clk_LE \
	-group {clk_stm_backup} \
	-group {clk_backup_4div_dig} \
	-group {clk_backup_4div_aon} \
	-group {VADC_*_ADCCLK_EVEN_backup} \
	-group {VADC_*_ADCCLK_ODD_backup} \
	-group {clk_cluster*_backup clk_bus*backup} \
	-group {clk_debug_trace_backup} \
	-group {clk_mcan_backup} \
	-group {clk_canfd_backup} \
	-group {clk_hsm_backup} \
	-group {sdldoclk_backup} \
	-group {clk_lin_backup clk_lin_bus_backup} \
	-group {clk_gtm_backup clk_gtm_aru_backup clk_gtm_half_backup} \
	-group {clk_qspi_backup} \
	-group {clk_work_peri_backup} \
	-group {clk_gptim_div2_backup} \
	-group {clk_gptim_div1_backup} \
	-group {cg_clk_mux_backup} \
	-group {sd0_mclk_divm_backup} \
	-group {clk_scr_div_backup} \
	-group {clk_gtim_backup} 



set_clock_groups -logically_exclusive -name pll_backup_LE \
	-group {clk_work_peri_backup} \
	-group {clk_cluster*_backup clk_bus*backup} \
	-group {clk_backup} \
	-group {clk_canfd_backup} 


set_clock_groups -logically_exclusive -name osc_clk_LE \
	-group {clk_stm_osc} \
	-group {clk_bak_4div_dig_osc} \
	-group {clk_bak_4div_osc} \
	-group {clk_cluster*_osc clk_bus*osc} \
	-group {clk_debug_trace_osc} \
	-group {clk_mcan_osc} \
	-group {VADC_*_ADCCLK_osc} \
	-group {clk_canfd_osc} \
	-group {clk_hsm_osc} \
	-group {sdldoclk_osc} \
	-group {clk_lin_osc clk_lin_bus_osc} \
	-group {clk_gtm_osc} \
	-group {clk_qspi_osc} \
	-group {clk_work_peri_osc} \
	-group {clk_gptim_div2_osc} \
	-group {clk_gptim_div1_osc} \
	-group {cg_clk_mux_osc} \
	-group {sd0_mclk_divm_osc} \
	-group {clk_gtim_osc} \
	-group {clk_scr_div_osc} 


set_clock_groups -logically_exclusive -name osc_clk_and_genclk_LE \
	-group {clk_osc} \
	-group {clk_bus*osc} 


set_clock_groups -logically_exclusive -name sys_clk_LE \
	-group {clk_stm_sysclk} \
	-group {clk_bak_4div_dig_sysclk} \
	-group {clk_bak_4div_sysclk} \
	-group {clk_cluster*_sysclk clk_bus*sysclk} \
	-group {clk_debug_trace_sysclk} \
	-group {VADC_*_ADCCLK_sysclk} \
	-group {clk_mcan_sysclk} \
	-group {clk_canfd_sysclk} \
	-group {clk_hsm_sysclk} \
	-group {sdldoclk_sysclk} \
	-group {clk_lin_sysclk clk_lin_bus_sysclk} \
	-group {clk_gtm_sysclk} \
	-group {clk_qspi_sysclk} \
	-group {clk_work_peri_sysclk} \
	-group {clk_gptim_div2_sysclk} \
	-group {clk_gptim_div1_sysclk} \
	-group {cg_clk_mux_sysclk} \
	-group {sd0_mclk_divm_sysclk} \
	-group {clk_gtim_sysclk} \
	-group {clk_scr_div_sysclk} 
	
set_clock_groups -logically_exclusive -name pll0_clk_LE \
	-group {clk_cluster*_pll0 clk_bus*pll0} \
	-group {clk_debug_trace_pll0} \
	-group {clk_mcan_pll0} \
	-group {clk_stm_pll0} 
	
set_clock_groups -logically_exclusive -name gptim_pll0_LE \
	-group {clk_gptim_div1_*} \
	-group {clk_gptim_div2_*} 



set_clock_groups -logically_exclusive -name pll1_clk_LE \
	-group {VADC_*_ADCCLK_EVEN_pll1} \
	-group {VADC_*_ADCCLK_ODD_pll1} \
	-group {clk_canfd_pll1} \
	-group {clk_hsm_pll1} \
	-group {sdldoclk_pll1} \
	-group {clk_lin_pll1 clk_lin_bus_pll1} \
	-group {clk_qspi_pll1 qspi*master_clk*_pll1 qspi*_out_internal_pll1*} \
	-group {cg_clk_mux_pll1} \
	-group {sd0_mclk_divm_pll1} \
	-group {sd0_tsclk_divm_pll1} 
	
	
set_clock_groups -logically_exclusive -name pll1_and_qspi_LE \
	-group {clk_pll1} \
	-group {clk_qspi_pll1 qspi*master_clk*_pll1 qspi*_out_internal_pll1*} 
	
set_clock_groups -logically_exclusive -name qspi_master_pll1_clk_LE \
	-group {qspi0_master_clk00_pll1} \
	-group {qspi0_master_clk01_pll1} \
	-group {qspi1_master_clk00_pll1} \
	-group {qspi1_master_clk01_pll1} \
	-group {qspi2_master_clk00_pll1} \
	-group {qspi2_master_clk01_pll1} \
	-group {qspi2_master_clk02_pll1} \
	-group {qspi2_master_clk03_pll1} \
    -group {qspi2_master_clk04_pll1} \
	-group {qspi3_master_clk00_pll1} \
	-group {qspi3_master_clk01_pll1} 





set_clock_groups -logically_exclusive -name pll2_clk_LE \
	-group {clk_gtm_pll2 clk_gtm_aru_pll2 clk_gtm_half_pll2} \
	-group {clk_qspi_pll2 qspi*_out_internal_pll2* qspi*_master_clk*_pll2} \
	-group {clk_work_peri_pll2} \
	-group {clk_gptim_div2_pll2} \
	-group {clk_gptim_div1_pll2} \
	-group {xspi_clk*} \
	-group {clk_gtim_pll2} 
	
set_clock_groups -logically_exclusive -name pll2_and_ioclk_LE \
	-group {clk_pll2} \
	-group {clk_qspi_pll2 qspi*_out_internal_pll2* qspi*_master_clk*_pll2} \
	-group {xspi_clk*} 
	
set_clock_groups -logically_exclusive -name xspi_LE \
	-group {xspi_clk_out_internal_a xspi_clk_out_a} 
	
set_clock_groups -logically_exclusive -name qspi_master_pll2_LE \
	-group {qspi0_master_clk00_pll2} \
	-group {qspi0_master_clk01_pll2} \
	-group {qspi1_master_clk00_pll2} \
	-group {qspi1_master_clk01_pll2} \
	-group {qspi2_master_clk00_pll2} \
	-group {qspi2_master_clk01_pll2} \
	-group {qspi2_master_clk02_pll2} \
	-group {qspi2_master_clk03_pll2} \
    -group {qspi2_master_clk04_pll2} \
	-group {qspi3_master_clk00_pll2} \
	-group {qspi3_master_clk01_pll2} 
	
	
	
#set_clock_groups -physically_exclusive -name clk_qspi_l3_relationship \
	-group {qspi0_slsi_clk0} \
	-group {qspi1_slsi_clk0} \
	-group {qspi1_slsi_clk1} \
	-group {qspi2_slsi_clk0} \
	-group {qspi2_slsi_clk1} \
	-group {qspi3_slsi_clk0} \
	-group {qspi3_slsi_clk1} 
	
set_clock_groups -physically_exclusive -name PE1_relationship \
	-group {clk_*_pll0} \
	-group {clk_*_pll1} \
	-group {clk_*_pll2} \
	-group {clk_*_backup} \
	-group {clk_*_sysclk} \
	-group {clk_*_osc} 



####chengzc add on 261224
set_clock_groups -physically_exclusive -name PE2_relationship \
    -group {clk_backup_4div_dig} \
	-group {clk_bak_4div_dig_osc} \
	-group {clk_bak_4div_dig_sysclk} 

set_clock_groups -physically_exclusive -name PE3_relationship \
    -group {clk_backup_4div_aon} \
	-group {clk_bak_4div_osc} \
	-group {clk_bak_4div_sysclk} 


