module c #(parameter int K=1)(input [31:0] v, input [3:0] n, output [3:0] y); assign y=v[n*2-K+:4]; endmodule
module t(input [31:0] v, input [3:0] n, output [3:0] y); c #(1+1) a(v,n,y);  endmodule
