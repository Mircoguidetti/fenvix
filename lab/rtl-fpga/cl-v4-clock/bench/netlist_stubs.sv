// For Yosys only (bench/crossings.py): the ports of the two primitives of Xilinx, empty. The parameters are whole numbers because its reader
// does not take real ones; the frequency is checked in simulation (bench/cl_top.sv) and in Vivado (aws/check_crossings.tcl).
module MMCME4_ADV #(
  parameter BANDWIDTH = "", parameter COMPENSATION = "", parameter int CLKIN1_PERIOD = 0, parameter int DIVCLK_DIVIDE = 1,
  parameter int CLKFBOUT_MULT_F = 0, parameter int CLKOUT0_DIVIDE_F = 0
) (
  input  logic CLKIN1, CLKIN2, CLKINSEL, CLKFBIN, RST, PWRDWN, DCLK, DEN, DWE, PSCLK, PSEN, PSINCDEC, CDDCREQ,
  input  logic [6:0] DADDR, input logic [15:0] DI,
  output logic CLKFBOUT, CLKOUT0, LOCKED,
  output logic CLKFBOUTB, CLKFBSTOPPED, CLKINSTOPPED, CLKOUT0B, CLKOUT1, CLKOUT1B, CLKOUT2, CLKOUT2B, CLKOUT3, CLKOUT3B, CLKOUT4, CLKOUT5, CLKOUT6,
  output logic [15:0] DO, output logic DRDY, PSDONE, CDDCDONE
);
endmodule

module BUFG (input logic I, output logic O);
endmodule
