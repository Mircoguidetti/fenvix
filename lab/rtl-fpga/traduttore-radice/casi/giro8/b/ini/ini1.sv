module ini1(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3, output reg [7:0] q4);
  reg [3:0] v0 = 15;
  reg signed [7:0] v1;
  reg [0:0] v2 = 1;
  reg signed [3:0] v3;
  reg signed [7:0] v4 = 202;
  initial begin v1[6:0] = ((v1 & v1) ^ v1); v0 = ((v1 < v1) ^ v1); if (v3) begin v3 = (v1 == v1); end if (v2) begin v1 = v1; end if ((8 < (v1 < v4))) begin v0 <= (v3 - (v2 - v4)); end else begin v4[6:0] = v2; end end
  initial begin if (v1) begin v1 = 9; end if (5) begin v0[2:0] = v3; end else begin if (v3) begin v0 = (8 | (v3 ^ v1)); end end v4[6:0] = 6; v0[2:0] = v4; if ((9 + (v2 | v4))) begin v0 = (v0 - (v2 == v0)); end else begin v4[6:0] = v3; end v1 <= v0; end
  always @(posedge clk) if (a) v3 <= d;
  always @(posedge clk) if (a) v4 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; q4 <= v4; end
endmodule
