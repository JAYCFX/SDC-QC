set OPT_STAGE fc
set TIMING_CHK IO
set sdc_mode func
set RTL_DFT 0
set synopsys_program_name dc_shell
set corner ss
set DESIGN_NAME qctest
## use the real LUT shipped in examples/lut/
set __SDCQC_LUT /home/fangxiang/AI/SDC-QC/examples/lut/proc_obtain_max_tran_uncertainty_from_LUT.tcl
if {[file exists $__SDCQC_LUT]} { source $__SDCQC_LUT }
unset __SDCQC_LUT
