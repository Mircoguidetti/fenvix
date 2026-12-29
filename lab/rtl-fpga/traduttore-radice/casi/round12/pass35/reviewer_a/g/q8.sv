module c #(parameter K=1)(input [31:0] v, input signed [3:0] n, output [3:0] y); assign y=v[n-K+:4]; endmodule
module t(input [31:0] v, input signed [3:0] n, output [7:0] y); c #(-9) a(v,n,y[3:0]); c #(-10) b(v,n,y[7:4]); endmodule
