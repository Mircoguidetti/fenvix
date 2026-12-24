module ini16(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg signed [2:0] v0;
  reg [7:0] v1;
  initial begin v0 = v0; end
  initial begin v1 = 1; v1 = 9; v0 = (v0 & 3); if (v0) begin v0 = v1; end end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
