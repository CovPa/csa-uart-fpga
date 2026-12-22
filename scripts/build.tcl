# Builds the bitstream for one board without a Vivado project.
# Run from anywhere:
#   vivado -mode batch -source scripts/build.tcl -tclargs main
#   vivado -mode batch -source scripts/build.tcl -tclargs loader
# Optional second argument: output folder (default: build/<board>)

set root [file normalize [file join [file dirname [info script]] ..]]
set board [lindex $argv 0]
set part xc7a35tcpg236-1

switch -- $board {
    main {
        set top top_mboard1sboard
        set sources {
            rtl/uart/uart_rx.v
            rtl/csa/full_adder.v
            rtl/csa/csa_8.v
            rtl/csa/rca10.v
            rtl/csa/csa_adder3.v
            rtl/main_board/top_mboard1sboard.v
        }
        set xdc constraints/main_board.xdc
    }
    loader {
        set top loader_top
        set sources {
            rtl/uart/uart_tx.v
            rtl/loader_board/loader_top.v
        }
        set xdc constraints/loader_board.xdc
    }
    default {
        puts "ERROR: give the board to build: main or loader"
        exit 1
    }
}

set out [file join $root build $board]
if {[llength $argv] > 1} { set out [file normalize [lindex $argv 1]] }
file mkdir $out

foreach f $sources { read_verilog [file join $root $f] }
read_xdc [file join $root $xdc]

synth_design -top $top -part $part
opt_design
place_design
route_design

report_utilization    -file [file join $out utilization.rpt]
report_timing_summary -file [file join $out timing_summary.rpt]
write_bitstream -force [file join $out $top.bit]
