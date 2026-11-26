onerror {resume}
add wave -label clk       /game_tb/clk
add wave -label reset     /game_tb/reset
add wave -label frametick /game_tb/frametick
add wave -label frame     -radix unsigned /game_tb/frame
add wave -divider "from ball.v (sent by the testbench)"
add wave -label p1scores  /game_tb/p1scores
add wave -label p2scores  /game_tb/p2scores
add wave -divider "inside game.v"
add wave -label state_0play_1pause_2over -radix unsigned /game_tb/g/state
add wave -label count     -radix unsigned /game_tb/g/count
add wave -label serves    -radix unsigned /game_tb/serves
add wave -divider "scores and HEX"
add wave -label score1    -radix unsigned /game_tb/score1
add wave -label score2    -radix unsigned /game_tb/score2
add wave -label HEX5_gfedcba -radix binary /game_tb/hex5
add wave -label HEX0_gfedcba -radix binary /game_tb/hex0
add wave -divider "winner"
add wave -label gameover  /game_tb/gameover
add wave -label winner    /game_tb/winner
add wave -label LEDR9_p1  /game_tb/ledr9
add wave -label LEDR0_p2  /game_tb/ledr0
