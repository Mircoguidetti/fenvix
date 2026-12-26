module t(input clk, input c, input [2:0] n, input [7:0] v, output logic [3:0] q); always_comb begin q = 0; if ($signed({c, n}) < 0) q = v[9:6]; end endmodule
