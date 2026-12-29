module t(input clk, input a); logic [7:0] c; always_ff @(posedge clk) c <= c + a; endmodule
