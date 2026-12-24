module ini6(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg signed [7:0] v0;
  reg [7:0] v1 = 6;
  reg signed [2:0] v2 = 1;
  reg [3:0] v3 = 12;
  initial begin if (((v1 < v2) < v0)) begin v2[1:0] = (4 == (v1 ^ v2)); end v3[2:0] = (v0 < v3); v1 = v1; if (7) begin v3 = v1; end else begin v0 = (v3 | v1); end end
  always @(posedge clk) if (a) v3 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
