package i_uni2_widp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_uni2_wido; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
import i_uni2_wido::*;
module i_uni2_wid(input clk, input [7:0] a, output logic [7:0] y);
  import i_uni2_widp::*;
  wire [D + X:0] m = '1;
  always_ff @(posedge clk) y <= a + 8'($bits(m));
endmodule
