onerror {resume}
add wave -label clk       /player_tb/clk
add wave -label reset     /player_tb/reset
add wave -label frametick /player_tb/frametick
add wave -label frame     -radix unsigned /player_tb/frame
add wave -label jump      /player_tb/jump
add wave -divider "output (pixels, y = 0 is the top of the screen)"
add wave -label playery -radix unsigned /player_tb/playery
add wave -divider "inside player.v"
add wave -label tap         /player_tb/dut/tap
add wave -label jumppending /player_tb/dut/jumppending
add wave -label y    -radix unsigned /player_tb/dut/y
add wave -label vy   -radix unsigned /player_tb/dut/vy
add wave -label up   /player_tb/dut/up
