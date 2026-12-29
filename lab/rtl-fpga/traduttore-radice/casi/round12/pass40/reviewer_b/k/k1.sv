module fa(input a,b,c, output s,o); assign {o,s}=a+b+c; specify (a=>s)=1; endspecify endmodule
module mx(output y, input a,b,s); wire n; not(n,s); wire p,q; and a1(p,a,n), a2(q,b,s); or(y,p,q); endmodule
module k1(input clk, input [7:0] a,b, input ci, sel, output [7:0] s, output co, output [7:0] y, output reg [7:0] r, output tri1 t); supply0 gnd; supply1 vdd; wire [8:0] c; assign c[0]=ci; fa f[7:0](.a(a),.b(b),.c(c[7:0]),.s(s),.o(c[8:1])); assign co=c[8]; mx m[7:0](y,a,b,{8{sel}}); assign t = vdd & sel;
 initial r=8'h3c; always @(posedge clk iff sel) r<=#1 r+{7'b0,gnd}+a; endmodule
