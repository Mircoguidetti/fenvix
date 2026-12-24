module ini12(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2);
  reg [0:0] v0 = 1;
  reg signed [2:0] v1;
  reg signed [2:0] v2 = 7;
  initial begin if (((v1 ^ v2) & 5)) begin v1[1:0] = ((v1 < v0) & (v1 ^ v2)); end v0 = v2; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; end
endmodule
