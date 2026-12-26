module c_lp_aq(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  localparam int idx = 8;
  localparam logic [7:0] Q = (P[idx -: 2] == 1) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule
