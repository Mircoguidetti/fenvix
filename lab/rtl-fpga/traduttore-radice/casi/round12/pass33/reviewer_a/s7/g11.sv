module s(input clk, output logic q = 1'b1); always_ff @(posedge clk) q <= ~q; endmodule
module t(input clk, output y, output logic [3:0] n); wire w; s u(clk, w); assign y = w; always_ff @(posedge w) n <= n + 1; endmodule
