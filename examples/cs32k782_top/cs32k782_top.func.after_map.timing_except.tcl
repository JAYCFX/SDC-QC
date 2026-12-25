## incr constraints for top func
if {[info exists synopsys_program_name] && $synopsys_program_name == "pt_shell" } {
	set_disable_clock_gating_check [get_cells -hier * -filter "ref_name !~ *DFF* && ref_name !~ *ICG* && ref_name =~ *A9T*"];#false clock gating check
	set_false_path -to [get_cells -hier * -filter "ref_name !~ *DFF* && ref_name !~ *ICG* && ref_name =~ *A9T*"];#false clock gating check
} else {
}

#2025111 added by wangming
set_disable_timing -from R -to SN [get_cells -hier * -filter "ref_name =~ *DFF*SRPQ*"]


