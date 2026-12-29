module b5(input clk, input [3:0] d, output var logic [3:0] q [2][3], output bit [0:3] z, output int n, output byte b, output time t, output integer ii, output string s);
 always_ff @(posedge clk) begin q[d[0]][d[2:1]] <= d; z <= d; n <= n + $signed(d); b <= -8'sd3 * d; t <= t + d; ii <= ii ^ d; s <= "abc"; end
endmodule
