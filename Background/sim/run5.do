# Run from the sim folder:  do run.do
transcript on
if {[file exists work]} { vdel -lib work -all }
vlib work

vlog -work work ../vga_adapter.v ../vga_address_translator.v ../vga_controller.v ../vga_pll.v
vlog -work work debug.v
vlog -work work ../ModelSim/tb_vga5.v

vsim -voptargs=+acc -L altera_mf_ver work.tb_vga5

add wave -radix unsigned /tb_vga5/CLOCK_50
add wave -radix binary   /tb_vga5/KEY
add wave -radix unsigned /tb_vga5/DUT/y_Q
add wave -radix unsigned /tb_vga5/DUT/stage
add wave -radix unsigned /tb_vga5/DUT/x
add wave -radix unsigned /tb_vga5/DUT/y
add wave -radix unsigned /tb_vga5/DUT/scx
add wave -radix unsigned /tb_vga5/DUT/scy
add wave -radix unsigned /tb_vga5/DUT/sbuildings_x
add wave -radix unsigned /tb_vga5/DUT/sbuildings_y
add wave -radix unsigned /tb_vga5/DUT/colour_sel
add wave -radix hex      /tb_vga5/DUT/VGA/color
add wave -radix hex      /tb_vga5/DUT/cc
add wave -radix hex      /tb_vga5/DUT/colour
add wave                 /tb_vga5/DUT/VGA/write
add wave -radix unsigned /tb_vga5/DUT/p1x
add wave -radix unsigned /tb_vga5/DUT/p1y
add wave -radix unsigned /tb_vga5/DUT/sp1x
add wave -radix unsigned /tb_vga5/DUT/sp1y
add wave -radix unsigned /tb_vga5/DUT/sp2x
add wave -radix unsigned /tb_vga5/DUT/sp2y

run 3ms
wave zoom full
