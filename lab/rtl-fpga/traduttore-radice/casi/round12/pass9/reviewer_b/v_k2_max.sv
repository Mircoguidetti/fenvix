// saturating subtraction and maximum of two 64-bit numbers, by the borrow
module t(input clk, input [63:0] a, b, input sel_min, output logic [63:0] m, output logic [63:0] sat, output logic gt);
  wire [64:0] d = {1'b0, a} - {1'b0, b}; wire [64:0] e = {1'b0, b} - {1'b0, a};
  assign m = (d[64] ^ sel_min) ? b : a; assign sat = d[64] ? '0 : d[63:0]; assign gt = e[64];
endmodule
