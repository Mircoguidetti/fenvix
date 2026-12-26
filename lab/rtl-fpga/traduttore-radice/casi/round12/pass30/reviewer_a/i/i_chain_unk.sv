package i_chain_unkp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_chain_unko; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_chain_unkq; import i_chain_unkp::*; export i_chain_unkp::*; endpackage
module i_chain_unk import i_chain_unkq::*;(input clk, input [7:0] a, output logic [7:0] y);
  
  
  always_ff @(posedge clk) y <= a + 8'((U ? 5 : 9));
endmodule
