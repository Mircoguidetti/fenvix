// Simulation only, never in the list of files for Vivado (bench/crossings.py checks it): the two primitives of Xilinx of fnxk_clock.sv, with the
// same names. They say nothing about jitter, phase or duty cycle. The clock itself comes from the program that runs the bench, which decides
// the instant of every edge: `clk_bench` and `locked_bench` are wired by bench/cl_top.sv.
module MMCME4_ADV #(
  parameter BANDWIDTH = "OPTIMIZED", parameter COMPENSATION = "AUTO", parameter real CLKIN1_PERIOD = 0.0, parameter int DIVCLK_DIVIDE = 1,
  parameter real CLKFBOUT_MULT_F = 5.0, parameter real CLKOUT0_DIVIDE_F = 1.0
) (
  input  logic CLKIN1, CLKIN2, CLKINSEL, CLKFBIN, RST, PWRDWN, DCLK, DEN, DWE, PSCLK, PSEN, PSINCDEC, CDDCREQ,
  input  logic [6:0] DADDR, input logic [15:0] DI,
  output logic CLKFBOUT, CLKOUT0, LOCKED,
  output logic CLKFBOUTB, CLKFBSTOPPED, CLKINSTOPPED, CLKOUT0B, CLKOUT1, CLKOUT1B, CLKOUT2, CLKOUT2B, CLKOUT3, CLKOUT3B, CLKOUT4, CLKOUT5, CLKOUT6,
  output logic [15:0] DO, output logic DRDY, PSDONE, CDDCDONE
);
  logic clk_bench, locked_bench;               // driven from outside
  assign CLKOUT0 = clk_bench;
  assign LOCKED = locked_bench && !RST;
  assign CLKFBOUT = CLKIN1;
  assign {CLKFBOUTB, CLKFBSTOPPED, CLKINSTOPPED, CLKOUT0B, CLKOUT1, CLKOUT1B, CLKOUT2, CLKOUT2B, CLKOUT3, CLKOUT3B, CLKOUT4, CLKOUT5, CLKOUT6} = '0;
  assign {DO, DRDY, PSDONE, CDDCDONE} = '0;
  // what the header asks for must be what the generator makes: frequency in kHz, as the registers of the top say it
  localparam int KHZ = int'(1.0e6 / CLKIN1_PERIOD * CLKFBOUT_MULT_F / DIVCLK_DIVIDE / CLKOUT0_DIVIDE_F);
  localparam int VCO = int'(1.0e6 / CLKIN1_PERIOD * CLKFBOUT_MULT_F / DIVCLK_DIVIDE);
  initial if (VCO < 800000 || VCO > 1600000 || CLKFBOUT_MULT_F < 2.0 || CLKFBOUT_MULT_F > 128.0) $error("MMCM out of its limits: VCO %0d kHz", VCO);
  // the shortest reset it takes is 5 ns (DS923, MMCM_RSTMINPULSE)
  longint rst_from = 0;                        // 0: not a reset, but the random values with which the simulation begins
  always @(posedge RST) rst_from <= $time > 10000 ? $time : 0;
  always @(negedge RST) if (rst_from != 0 && $time - rst_from < 5000) $error("MMCM: reset of %0d ps, the shortest is 5000", $time - rst_from);
endmodule

module BUFG (input logic I, output logic O);
  assign O = I;
endmodule
