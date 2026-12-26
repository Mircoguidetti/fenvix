module sub(input i, output o); assign o=i; endmodule
module t(input clk, input a,b, output y); wire p; pullup(p); sub s(p,y); endmodule
