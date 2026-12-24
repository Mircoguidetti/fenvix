module ini29(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3, output reg [7:0] q4);
  reg signed [0:0] v0;
  reg [2:0] v1;
  reg signed [7:0] v2;
  reg signed [3:0] v3;
  reg [2:0] v4 = 5;
  initial begin v3 = (2 < (v1 & v0)); v2 = v1; v2 = v1; end
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; q4 <= v4; end
endmodule
