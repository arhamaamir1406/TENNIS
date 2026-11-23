onerror {resume}
add wave -label clk       /player_tb/clk
add wave -label reset     /player_tb/reset
add wave -label frametick /player_tb/frametick
add wave -label frame     -radix unsigned /player_tb/frame
add wave -label jump      /player_tb/jump
add wave -divider "output (pixels)"
add wave -label height -radix unsigned -format analog-step -min 0 -max 168 -height 100 /player_tb/height
add wave -label playery_num -radix unsigned /player_tb/playery
add wave -divider "inside player.v"
add wave -label tap         /player_tb/dut/tap
add wave -label jumppending /player_tb/dut/jumppending
add wave -label y    -radix unsigned /player_tb/dut/y
add wave -label vy   -radix unsigned /player_tb/dut/vy
add wave -label up   /player_tb/dut/up
