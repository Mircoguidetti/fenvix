// w5 countones wide
module t(input [99:0] a, output [15:0] g, h); assign g = {8'($countones(a)), 1'($onehot(a & 100'(-$signed({1'b0,a})))), 7'($clog2(a[69:0]))}; logic [7:0] n; logic [6:0] l; always_comb begin n = 0; for (int i = 0; i < 100; i++) n += 8'(a[i]); l = 0; for (int i = 0; i < 70; i++) if (a[69:0] > (70'd1 << i)) l = i + 1; end assign h = {n, a != 0, l}; endmodule
