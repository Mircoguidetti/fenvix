module ini25(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg [0:0] v0 = 1;
  reg signed [3:0] v1 = 3;
  initial begin v0 = v1; v1 = (4 & (v0 == v0)); if (v0) begin v1 = ((v1 + v0) + v1); end else begin v1[2:0] = 9; end v0 = v1; v0 = 7; if (v1) begin if (6) begin v1 = v1; end else begin v0 = v0; end end else begin v0 = v0; end end
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
