module f22_clog_big(input clk, input [7:0] a, output reg [39:0] q); localparam P = $clog2(33'h1_0000_0001), Q = 2**33, R = 64'd1 << 35, T = -7 / 2, U = -7 % 4, V = 7 >>> 1; always @(posedge clk) q <= a + P + Q + R + T + U + V;
endmodule
