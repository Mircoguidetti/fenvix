module c #(parameter K=1)(input [32:1] v, input signed [3:0] n, output [3:0] y); assign y=v[n-K+:4]; endmodule
module t(input [32:1] v, input signed [3:0] n, output [3:0] y); c #(-2) a(v,n,y); endmodule
