package i_par_sump; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_par_sumo; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
module i_par_sum(input clk, input [7:0] a, output logic [7:0] y);
  parameter logic [3:0] D = i_par_sump::D; parameter logic [3:0] X = i_par_sump::X; parameter logic U = i_par_sump::U; parameter logic [7:0] V = i_par_sump::V;
  localparam logic [7:0] QQ = (D + X) >> 1;
  always_ff @(posedge clk) y <= a + 8'(QQ);
endmodule
