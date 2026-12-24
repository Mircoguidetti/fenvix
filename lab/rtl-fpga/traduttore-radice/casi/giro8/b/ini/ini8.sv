module ini8(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2);
  reg signed [2:0] v0;
  reg signed [3:0] v1 = 12;
  reg signed [0:0] v2;
  initial begin v2 = v0; v1 = v1; if (((v1 ^ v0) + (v1 - v1))) begin v1 = (v0 & (v2 == v0)); end if ((v0 == v1)) begin v1 <= (v0 ^ (v0 < v2)); end else begin v1 = (v2 - (v2 ^ v0)); end v2 = v2; v0 = (5 == 0); end
  initial begin v2 = ((v2 ^ v0) + 3); v2 = (v0 - (v0 ^ v2)); if ((v1 + (v1 - v2))) begin if (v0) begin v0[1:0] = (5 == (v0 | v2)); end end else begin v2 = 8; end v2 = (v1 < v1); v0[1:0] = ((v0 & v2) & (v0 - v2)); end
  always @(posedge clk) if (a) v0 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; end
endmodule
