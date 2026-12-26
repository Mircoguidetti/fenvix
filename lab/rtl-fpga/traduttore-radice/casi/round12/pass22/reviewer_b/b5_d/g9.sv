module c #(parameter int A[3]='{1,2,3}, parameter string S="x")(output [31:0] o); assign o=A[0]*100+A[1]*10+A[2]+(S=="ab"?1000:0); endmodule
module t(input clk, input a, output [31:0] y,e,y1,e1); c #(.A('{4,5,6}),.S("ab")) u(y); assign e=1456; c v(y1); assign e1=123; endmodule
