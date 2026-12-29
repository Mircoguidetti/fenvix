module t(input clk, input a); logic q; always_ff @(posedge clk) q <= a; endmodule
