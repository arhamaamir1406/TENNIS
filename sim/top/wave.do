onerror {resume}
add wave -label SW9_reset {/top_tb/SW[9]}
add wave -label KEY0_p1   {/top_tb/KEY[0]}
add wave -label KEY3_p2   {/top_tb/KEY[3]}
add wave -label frametick /top_tb/dut/frametick
add wave -label frame     -radix unsigned /top_tb/frame
add wave -divider "physics (pixels)"
add wave -label ballx      -radix unsigned -format analog-step -min 0 -max 319 -height 60 /top_tb/dut/ballx
add wave -label ballheight -radix unsigned -format analog-step -min 0 -max 212 -height 60 /top_tb/ballheight
add wave -label p1height   -radix unsigned -format analog-step -min 0 -max 168 -height 60 /top_tb/p1height
add wave -label p2height   -radix unsigned -format analog-step -min 0 -max 168 -height 60 /top_tb/p2height
add wave -label ballx_num -radix unsigned /top_tb/dut/ballx
add wave -label bally_num -radix unsigned /top_tb/dut/bally
add wave -label p1y_num   -radix unsigned /top_tb/dut/p1y
add wave -label p2y_num   -radix unsigned /top_tb/dut/p2y
add wave -divider "vga_min (positions it draws)"
add wave -label draw_state -radix unsigned /top_tb/dut/screen/y_Q
add wave -label drawn_bx   -radix unsigned /top_tb/dut/screen/bx
add wave -label drawn_by   -radix unsigned /top_tb/dut/screen/by
add wave -label drawn_p1y  -radix unsigned /top_tb/dut/screen/p1y
add wave -label drawn_p2y  -radix unsigned /top_tb/dut/screen/p2y
