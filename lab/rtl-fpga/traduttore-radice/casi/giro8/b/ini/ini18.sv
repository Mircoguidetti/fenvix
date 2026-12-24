module ini18(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2);
  reg [0:0] v0;
  reg [3:0] v1;
  reg signed [3:0] v2;
  initial begin v1 = (v1 | (v1 < v1)); if ((v0 == v1)) begin if (3) begin v0 = v1; end end else begin v0 = v0; end v0 = (5 - (v1 + v2)); end
  initial begin v1[2:0] = v1; end
  always @(posedge clk) if (a) v2 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; end
endmodule
