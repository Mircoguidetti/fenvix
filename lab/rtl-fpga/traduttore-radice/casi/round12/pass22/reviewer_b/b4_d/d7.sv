module sub(output o, input i); assign o=i; endmodule
module t(input clk, input a,b, output y); wire w; sub s1(w,a); sub s2(w,b); assign y=w; endmodule
