package i_chain_fewp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_chain_fewo; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_chain_fewq; import i_chain_fewp::*; export i_chain_fewp::*; endpackage
module i_chain_few import i_chain_fewq::*;(input clk, input [7:0] a, output logic [7:0] y);
  
  logic [7:0] m [D + X];
  always_ff @(posedge clk) y <= a + 8'($size(m));
endmodule
