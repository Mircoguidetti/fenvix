module ini13(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg [7:0] v0;
  reg [0:0] v1 = 0;
  reg signed [2:0] v2;
  reg signed [0:0] v3 = 0;
  initial begin v0[6:0] = v2; v2 = ((v3 < v2) < v3); v3 = (v0 | (v0 + v3)); v1 = v1; v3 = ((v2 & v3) < 5); v2[1:0] = ((v2 == v0) | v2); end
  always @(posedge clk) if (a) v2 <= d;
  always @(posedge clk) if (a) v3 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
