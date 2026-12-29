module m(input [3:0] a[3], output [3:0] y[3]); assign y=a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); wire [3:0] p[3], q[3]; assign p='{a,~a,4'd3}; m u(p,q); assign y=q[0]^q[1]&q[2]; endmodule
