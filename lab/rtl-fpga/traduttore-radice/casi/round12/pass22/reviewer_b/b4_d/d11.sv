module t(input clk, input a,b, output y); wire w; buf g(w,a); and h(w,b,b); assign y=w; endmodule
