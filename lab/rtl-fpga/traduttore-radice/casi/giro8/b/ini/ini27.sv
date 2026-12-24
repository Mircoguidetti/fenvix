module ini27(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg signed [2:0] v0 = 6;
  reg signed [2:0] v1 = 4;
  initial begin v1 = 7; v0[1:0] = 0; if (((v0 + v1) + v1)) begin v1 = v0; end else begin if (v0) begin v1 <= (v1 & v0); end else begin v0 = v1; end end v1[1:0] = ((v1 & v0) | (v0 < v0)); v0[1:0] = v1; end
  always @(posedge clk) if (a) v1 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
