## ============================================================================
## regression demo entry for the SDC-QC one-shot run.
## Run:  bash .opencode/skills/sdc-qc/scripts/sdc_qc_run.sh \
##           -entry examples/regression/entry.tcl \
##           -profile examples/regression/qctest.profile.tcl
## Expect: verdict PASS (a deliberately broken variant is shown commented).
## ============================================================================
set OPT_STAGE fc
set TIMING_CHK IO
set sdc_mode func
set RTL_DFT 0
set synopsys_program_name dc_shell
set corner ss
set DESIGN_NAME qctest
## LUT proc is loaded by the profile (qctest.profile.tcl)

## a real clock
create_clock -name clk_test -period [expr 1000.0/100] clk_port -add

## real margin path (LUT proc loaded by profile)
set minimum_period [expr 0.85 * (1000/300)]
set lut_ref [select_lut_array_name $corner 9T]
set F [dict get $common_corner_params $corner F]
set data_trans [expr {$minimum_period * $F}]
set clock_trans [expr {$data_trans / 2.0}]
set margins [interpolate_lut $data_trans $clock_trans $lut_ref]
set_clock_uncertainty -setup [lindex $margins 0] clk_test

## The QC verifier flags these as FAIL - uncomment to see the report fail:
# set_case_analysis static [get_pins u_demo/D]
# set_clock_uncertainty -setup -19.858 clk_bad
