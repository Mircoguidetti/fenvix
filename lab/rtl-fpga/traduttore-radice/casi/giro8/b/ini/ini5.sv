module ini5(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg [7:0] v0 = 131;
  reg signed [3:0] v1;
  reg [2:0] v2 = 1;
  reg signed [2:0] v3;
  initial begin v2[1:0] = 6; v3 = v1; v3 <= ((v0 | v2) & v2); v1 = (1 & 1); v2 <= v1; v0 = v0; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
