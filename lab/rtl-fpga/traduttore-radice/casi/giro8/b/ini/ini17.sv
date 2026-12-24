module ini17(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg [2:0] v0;
  reg [7:0] v1;
  reg signed [7:0] v2 = 36;
  reg [7:0] v3;
  initial begin if (7) begin if ((v3 - (v1 == v0))) begin v3[6:0] = (v1 == (v0 - v1)); end else begin v1[6:0] = v3; end end else begin v0 = v2; end if (4) begin v3 = v3; end v3 = 9; v0 = v0; v3 = (v3 - (v3 == v3)); end
  always @(posedge clk) if (a) v2 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
