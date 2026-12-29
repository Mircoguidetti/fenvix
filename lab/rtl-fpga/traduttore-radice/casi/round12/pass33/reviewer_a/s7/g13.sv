module s(input clk, output logic q); always_ff @(posedge clk) q <= ~q; endmodule
module t(input clk, output y, output logic [3:0] n); logic w = 1; s u(clk, w); assign y = w; always_ff @(negedge w) n <= n + 1; endmodule
