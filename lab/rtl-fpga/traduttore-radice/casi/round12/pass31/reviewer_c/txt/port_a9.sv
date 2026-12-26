//C clk=2
module c1(input clk, input var int e [2] = '{3, 4}, output int q); initial q = e[0]; always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output int y); int z [2] = '{7, 8}; always_ff @(posedge clk) z[0] <= z[0] + 1; c1 u0(clk, z, y); endmodule
