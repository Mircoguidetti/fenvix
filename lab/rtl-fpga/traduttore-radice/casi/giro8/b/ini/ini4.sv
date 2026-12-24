module ini4(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg signed [2:0] v0;
  reg signed [3:0] v1 = 3;
  initial begin v1 = ((v0 - v0) & 0); v0 = v0; v0[1:0] = v1; v1 = 9; v1 = 5; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
