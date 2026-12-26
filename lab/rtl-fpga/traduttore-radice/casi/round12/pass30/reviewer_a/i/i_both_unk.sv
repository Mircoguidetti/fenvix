package i_both_unkp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_both_unko; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
module i_both_unk import i_both_unkp::D, i_both_unkp::X, i_both_unkp::U, i_both_unkp::V;(input clk, input [7:0] a, output logic [7:0] y);
  import i_both_unko::*;
  
  always_ff @(posedge clk) y <= a + 8'((U ? 5 : 9));
endmodule
