package i_par_castp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_par_casto; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
module i_par_cast(input clk, input [7:0] a, output logic [7:0] y);
  parameter logic [3:0] D = i_par_castp::D; parameter logic [3:0] X = i_par_castp::X; parameter logic U = i_par_castp::U; parameter logic [7:0] V = i_par_castp::V;
  logic [7:0] m [4'(D + X)];
  always_ff @(posedge clk) y <= a + 8'($size(m));
endmodule
