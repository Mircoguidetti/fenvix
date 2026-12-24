module ini7(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg [2:0] v0;
  reg [0:0] v1;
  initial begin v0 = (v1 & (v1 + v1)); v0 = ((v0 | v1) ^ v0); v1 = v0; v1 = ((v0 == v1) + (v1 - v1)); v1 = 0; v0 = (v0 < v0); end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
