module ini28(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3, output reg [7:0] q4);
  reg signed [2:0] v0 = 0;
  reg [2:0] v1 = 5;
  reg [7:0] v2 = 193;
  reg signed [3:0] v3 = 1;
  reg [0:0] v4 = 1;
  initial begin v1[1:0] = v3; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; q4 <= v4; end
endmodule
