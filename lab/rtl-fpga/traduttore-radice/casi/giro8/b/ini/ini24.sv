module ini24(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3, output reg [7:0] q4);
  reg signed [7:0] v0 = 35;
  reg [0:0] v1;
  reg signed [2:0] v2;
  reg signed [0:0] v3 = 1;
  reg [2:0] v4;
  initial begin v0[6:0] = 2; v3 = (v1 == v3); v0 = v2; end
  initial begin v2 = ((v3 + v2) - (v4 ^ v3)); if (4) begin v3 = (v2 + (v1 | v1)); end else begin if (((v4 + v0) ^ v2)) begin v2[1:0] = ((v3 + v0) & (v3 == v3)); end end end
  always @(posedge clk) if (a) v0 <= d;
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) if (a) v2 <= d;
  always @(posedge clk) if (a) v4 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; q4 <= v4; end
endmodule
