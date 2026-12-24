module ini22(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2);
  reg signed [7:0] v0 = 216;
  reg [0:0] v1 = 1;
  reg [2:0] v2 = 4;
  initial begin v1 = (v0 == (v1 - v2)); v1 = v1; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; end
endmodule
