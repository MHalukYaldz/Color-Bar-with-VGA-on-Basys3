# Vivado Project Mode: rebuild current project and export reports.
proc vga_build {} {
    set jobs 4
    set project_dir [get_property DIRECTORY [current_project]]
    set stamp [clock format [clock seconds] -format %Y%m%d_%H%M%S]
    set report_dir [file join $project_dir reports_$stamp]
    file mkdir $report_dir

    if {[current_design -quiet] ne ""} { close_design }
    reset_run synth_1
    launch_runs synth_1 -jobs $jobs
    wait_on_run synth_1
    if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
        error "Synthesis failed: [get_property STATUS [get_runs synth_1]]"
    }

    launch_runs impl_1 -to_step write_bitstream -jobs $jobs
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
        error "Implementation/bitstream failed: [get_property STATUS [get_runs impl_1]]"
    }

    open_run impl_1
    report_clocks         -file [file join $report_dir clocks.rpt]
    check_timing -verbose -file [file join $report_dir check_timing.rpt]
    report_methodology    -file [file join $report_dir methodology.rpt]
    report_timing_summary -file [file join $report_dir timing_summary.rpt]
    report_utilization    -file [file join $report_dir utilization.rpt]
    report_drc            -file [file join $report_dir drc.rpt]
    report_route_status   -file [file join $report_dir route_status.rpt]
    report_clock_interaction -file [file join $report_dir clock_interaction.rpt]
    report_power          -file [file join $report_dir power.rpt]
	report_timing_summary -report_unconstrained \
    -file $report_dir/timing_full.rpt

	report_timing \
    -to [get_ports {vga_r[*] vga_g[*] vga_b[*] vga_hs vga_vs}] \
    -max_paths 20 \
    -file $report_dir/vga_output_timing.rpt

report_cdc -file $report_dir/cdc.rpt
    puts "BUILD COMPLETED. Reports: $report_dir"
    puts "Implementation status: [get_property STATUS [get_runs impl_1]]"
}
vga_build