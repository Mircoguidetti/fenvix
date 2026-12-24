module ini19(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg [3:0] v0;
  reg signed [7:0] v1 = 141;
  reg signed [2:0] v2 = 2;
  reg [3:0] v3;
  initial begin v1 = 0; v3 = 9; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
