module ini2(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg [3:0] v0 = 12;
  reg signed [7:0] v1 = 84;
  initial begin v1 = ((v1 ^ v1) == 6); v1[6:0] = (v1 | (v1 + v1)); v0 = v1; v0 = (v0 | v0); end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
