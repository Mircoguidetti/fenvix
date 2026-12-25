module t_ck(input clk, input a, b, output y); wire w; tran t(w, a); assign y = w; endmodule
