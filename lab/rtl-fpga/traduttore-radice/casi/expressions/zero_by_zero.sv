// 0 / 0 made with wires: Verilator writes 0 or 1, and its trees do not say which
module zero_by_zero(input clk, input [1:0] a, input [2:0] b, input [15:0] c, output reg [3:0] q);
  wire [3:0] x = a >> 9, y = b >> 9; wire [15:0] w = (x / y) | c;
  always @(posedge clk) q <= w;
endmodule
