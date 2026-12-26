package i_both_sump; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_both_sumo; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
module i_both_sum import i_both_sump::D, i_both_sump::X, i_both_sump::U, i_both_sump::V;(input clk, input [7:0] a, output logic [7:0] y);
  import i_both_sumo::*;
  localparam logic [7:0] QQ = (D + X) >> 1;
  always_ff @(posedge clk) y <= a + 8'(QQ);
endmodule
