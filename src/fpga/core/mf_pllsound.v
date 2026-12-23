`timescale 1 ps / 1 ps
//
// Sound MCU PLL for Analogue Pocket openFPGA (Cyclone V 5CEBA4F23C8)
// Generates exact 8.000000 MHz clock for the Juno First i8039 sound MCU
// from the Pocket's 74.25 MHz reference clock (clk_74a).
//
module mf_pllsound (
	input  wire refclk,
	input  wire rst,
	output wire outclk_0,
	output wire locked
);

	mf_pllsound_0002 mf_pllsound_inst (
		.refclk   (refclk),
		.rst      (rst),
		.outclk_0 (outclk_0),
		.locked   (locked)
	);

endmodule
