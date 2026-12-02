onerror {resume}
add wave -label clk       /ball_tb/clk
add wave -label reset     /ball_tb/reset
add wave -label frametick /ball_tb/frametick
add wave -label frame     -radix unsigned /ball_tb/frame
add wave -label serve     /ball_tb/serve
add wave -divider "outputs (pixels, y = 0 is the top of the screen)"
add wave -label ballx -radix unsigned /ball_tb/ballx
add wave -label bally -radix unsigned /ball_tb/bally
add wave -divider "racquets"
add wave -label p1y -radix unsigned /ball_tb/p1y
add wave -label p2y -radix unsigned /ball_tb/p2y
add wave -label hitp1 /ball_tb/test/hitp1
add wave -label hitp2 /ball_tb/test/hitp2
add wave -divider "power shot"
add wave -label sweet1 /ball_tb/test/sweet1
add wave -label sweet2 /ball_tb/test/sweet2
add wave -label power  /ball_tb/test/power
add wave -label freeze -radix unsigned /ball_tb/test/freeze
add wave -label speedx -radix unsigned /ball_tb/test/speedx
add wave -divider "points"
add wave -label p1scores  /ball_tb/p1scores
add wave -label p2scores  /ball_tb/p2scores
add wave -label p1points  -radix unsigned /ball_tb/p1points
add wave -label p2points  -radix unsigned /ball_tb/p2points
add wave -divider "inside ball.v (1/16 px)"
add wave -label inplay /ball_tb/test/inplay
add wave -label x    -radix unsigned /ball_tb/test/x
add wave -label y    -radix unsigned /ball_tb/test/y
add wave -label vy   -radix unsigned /ball_tb/test/vy
add wave -label up   /ball_tb/test/up
add wave -label left /ball_tb/test/left
