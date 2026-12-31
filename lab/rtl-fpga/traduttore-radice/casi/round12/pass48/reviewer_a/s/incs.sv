
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_ff @(posedge clk) if (rst) y <= 0; else begin automatic logic [31:0] t = y; t += a; t -= b; t ^= 5; t <<= 1; t++; y <= t; end
endmodule
