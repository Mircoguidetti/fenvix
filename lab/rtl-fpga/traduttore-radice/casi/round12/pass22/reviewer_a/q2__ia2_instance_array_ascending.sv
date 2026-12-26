// ia2 instance array ascending
module sub(input [1:0] p, output o); assign o = p[1] & ~p[0]; endmodule
module t(input [7:0] a, output [3:0] g, h); sub u[0:3](a, g); assign h = {a[7]&~a[6],a[5]&~a[4],a[3]&~a[2],a[1]&~a[0]}; endmodule
