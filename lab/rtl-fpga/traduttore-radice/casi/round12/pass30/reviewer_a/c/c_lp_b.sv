module c_lp_b(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  localparam logic [7:0] Q = (P[8]) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule
