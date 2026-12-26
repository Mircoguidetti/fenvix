module i_loc_sum(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31;
  localparam logic [7:0] QQ = (D + X) >> 1;
  always_ff @(posedge clk) y <= a + 8'(QQ);
endmodule
