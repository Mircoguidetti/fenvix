module c_lp_ah(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [1:0] A [2] = '{2'bx1, 2'b01};
  localparam logic [7:0] Q = (A[1] == 1) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule
