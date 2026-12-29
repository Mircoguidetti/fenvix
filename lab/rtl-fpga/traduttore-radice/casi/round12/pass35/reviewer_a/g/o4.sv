module c #(parameter W=3)(input [32:1] v, input [2:0] s, output y); assign y=v[s*W+s+1]; endmodule
module t(input [32:1] v, input [2:0] s, output [3:0] y); c #(1) a(v,s,y[0]); c #(2) b(v,s,y[1]);c #(3) d(v,s,y[2]); assign y[3]=0; endmodule
