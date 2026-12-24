module ini0(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg signed [7:0] v0 = 103;
  reg [0:0] v1 = 0;
  reg [7:0] v2 = 147;
  reg signed [2:0] v3;
  initial begin v3 = (v1 - (v0 == v2)); v3[1:0] = v1; v2 = 1; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
