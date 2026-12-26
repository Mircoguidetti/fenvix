package i_par_widp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_par_wido; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
module i_par_wid(input clk, input [7:0] a, output logic [7:0] y);
  parameter logic [3:0] D = i_par_widp::D; parameter logic [3:0] X = i_par_widp::X; parameter logic U = i_par_widp::U; parameter logic [7:0] V = i_par_widp::V;
  wire [D + X:0] m = '1;
  always_ff @(posedge clk) y <= a + 8'($bits(m));
endmodule
