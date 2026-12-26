package i_unit_prtp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_unit_prto; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
import i_unit_prtp::*;
module i_unit_prt(input clk, input [7:0] a, output logic [7:0] y);
  
  
  always_ff @(posedge clk) y <= a + 8'((V[9:4] == 3 ? 5 : 9));
endmodule
