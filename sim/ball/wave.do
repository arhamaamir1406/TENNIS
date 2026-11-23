onerror {resume}
add wave -label clk       /ball_tb/clk
add wave -label reset     /ball_tb/reset
add wave -label frametick /ball_tb/frametick
add wave -label frame     -radix unsigned /ball_tb/frame
add wave -divider "outputs (pixels)"
add wave -label ballx  -radix unsigned -format analog-step -min 0 -max 319 -height 100 /ball_tb/ballx
add wave -label height -radix unsigned -format analog-step -min 0 -max 212 -height 100 /ball_tb/height
add wave -label ballx_num -radix unsigned /ball_tb/ballx
add wave -label bally_num -radix unsigned /ball_tb/bally
add wave -divider "inside ball.v (1/16 px)"
add wave -label x    -radix unsigned /ball_tb/test/x
add wave -label y    -radix unsigned /ball_tb/test/y
add wave -label vy   -radix unsigned /ball_tb/test/vy
add wave -label up   /ball_tb/test/up
add wave -label left /ball_tb/test/left
