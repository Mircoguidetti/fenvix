module t_cj(input clk, input a, b, output y); wire w; pulldown (w); bufif1 (w, a, b); assign y = w; endmodule
