module m6(input clk, input signed [7:0] e, input [7:0] d, output reg [7:0] q0, q1);
  typedef logic signed [4:0] t5;
  wire t5 w0 = d[4:0];
  always @(posedge clk) begin q0 <= (e > w0[3:0]); q1 <= w0[3:0]; end
endmodule
