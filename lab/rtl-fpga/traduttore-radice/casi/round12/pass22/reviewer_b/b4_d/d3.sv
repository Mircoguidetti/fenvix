module t(input clk, input a,b, output y); buf (pull1, strong0) g(y,a); buf (strong1, pull0) h(y,b); endmodule
