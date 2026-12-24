module ini3(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2);
  reg signed [2:0] v0;
  reg signed [0:0] v1 = 0;
  reg signed [3:0] v2;
  initial begin v2[2:0] = v2; v2 = (v2 == (v0 + v0)); v0 = v0; v1 = 6; v1 = (v2 & (v0 & v2)); end
  initial begin v2 = 8; end
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; end
endmodule
