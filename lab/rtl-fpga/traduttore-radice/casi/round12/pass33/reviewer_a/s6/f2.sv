module t(input clk, input [3:0] a, input [3:0] d, output logic [3:0] n); wire w = ~(a[0] & a[1]) ^ a[2]; always_ff @(negedge w) n <= n + d; endmodule
