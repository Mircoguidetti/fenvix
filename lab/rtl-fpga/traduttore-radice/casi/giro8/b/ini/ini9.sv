module ini9(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg signed [0:0] v0;
  reg [7:0] v1 = 136;
  reg signed [2:0] v2;
  reg [2:0] v3 = 1;
  initial begin if (((v3 - v2) == (v1 ^ v1))) begin v2 = (v0 < v0); end else begin v3 = v1; end if ((v2 + 0)) begin v3[1:0] = (v1 < v0); end v1 = 9; end
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
