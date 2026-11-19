# 50 MHz board clock; the PLL makes the 25 MHz VGA clock from it
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_pll_clocks
derive_clock_uncertainty
