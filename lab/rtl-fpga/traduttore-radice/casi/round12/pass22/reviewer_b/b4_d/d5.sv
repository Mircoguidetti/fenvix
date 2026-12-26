module t(input clk, input a,b, output y); trireg w; bufif1 g(w,a,b); assign y=w; endmodule
