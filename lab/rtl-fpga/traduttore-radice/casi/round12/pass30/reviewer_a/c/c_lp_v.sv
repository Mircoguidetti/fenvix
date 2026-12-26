module c_lp_v(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  localparam logic [7:0] Q = (X inside {4'b1000, 4'b1010}) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule
