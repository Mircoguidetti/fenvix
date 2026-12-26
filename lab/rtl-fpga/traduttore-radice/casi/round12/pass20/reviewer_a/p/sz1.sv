
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0][7:0] m [5:2]; assign o = $size(m) + $size(m, 2) * 8 + $left(m) * 64 + $low(m) * 512 + $bits(m) * 4096 + $increment(m) * 65536 * 16 + $dimensions(m) * 32'h1000000 + $unpacked_dimensions(m) * 32'h10000000; assign e = 4 + 4 * 8 + 5 * 64 + 2 * 512 + 128 * 4096 + 65536 * 16 + 3 * 32'h1000000 + 32'h10000000;
endmodule
