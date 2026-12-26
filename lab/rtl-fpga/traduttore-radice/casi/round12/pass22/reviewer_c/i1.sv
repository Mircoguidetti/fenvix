module so #(parameter W=4)(input clk, input [W-1:0] a, output logic signed [W-1:0] o, output logic [W-1:0] u); assign o=a; assign u=a; endmodule
module t1(input clk, input [3:0] a, output logic [7:0] y, e); logic [7:0] z; so u(.clk,.a(a),.o(y),.u(z)); assign e={{4{a[3]}},a}; endmodule
module t2(input clk, input [7:0] a, output logic [3:0] y, e); so #(8) u(clk,a,y,); assign e=a[3:0]; endmodule
module t3(input clk, input [3:0] a, output logic [7:0] y, e); so u(clk,a,{y[0],y[7:1]},); wire [7:0] z={{4{a[3]}},a}; assign e={z[6:0],z[7]}; endmodule
module t4(input clk, input [3:0] a, output logic [7:0] y, e); so u(clk,a+4'd3,y[5:2],y[7:6]); assign {y[1:0]}=0; wire [3:0] z=a+3; assign e={z[1:0],z,2'b0}; endmodule
module t5(input clk, input [3:0] a, output logic [7:0] y, e); logic [7:0] m[2]; so u(clk,a,m[1],m[0]); assign y=m[1]^m[0]; assign e={{4{a[3]}},4'b0}; endmodule
module inp(input signed [7:0] s, input [7:0] u, output [7:0] y); assign y=s^{u[3:0],u[7:4]}; endmodule
module t6(input clk, input signed [3:0] a, output [7:0] y, e); inp u(a,a,y); wire [7:0] z={{4{a[3]}},a}; assign e=z^{z[3:0],z[7:4]}; endmodule
module t7(input clk, input signed [3:0] a, output [7:0] y, e); inp u(a+4'sd1,a+4'd1,y); wire signed [7:0] z=a+4'sd1; wire [7:0] v={4'b0,a}+1; assign e=z^{v[3:0],v[7:4]}; endmodule
module t8(input clk, input signed [3:0] a, output [7:0] y, e); inp u({a},a[2:0],y); wire [7:0] z={4'b0,a}; wire [7:0] v={5'b0,a[2:0]}; assign e=z^{v[3:0],v[7:4]}; endmodule
module t9(input clk, input signed [3:0] a, output [7:0] y, e); function automatic [7:0] f(input signed [7:0] s, input [7:0] u); return s^{u[3:0],u[7:4]}; endfunction assign y=f(a,a+4'd1); wire [7:0] z={{4{a[3]}},a}; wire [7:0] v={4'b0,a}+1; assign e=z^{v[3:0],v[7:4]}; endmodule
module t10(input clk, input signed [3:0] a, output [7:0] y, e); function automatic signed [3:0] f(input [3:0] s); return s; endfunction assign y=f(a)+8'sd0; assign e={{4{a[3]}},a}; endmodule
module t11(input clk, input signed [3:0] a, output [7:0] y, e); function automatic signed [3:0] f(input [3:0] s); return s; endfunction assign y=f(a); assign e={{4{a[3]}},a}; endmodule
module t12(input clk, input signed [3:0] a, output [7:0] y, e); wire [3:0] n; not g[3:0](n,a); and h(y[0],a[0],a[1],n[2]); xor k(y[1],a[0],a[1],a[2]); assign y[7:2]=0; assign e={a[0]^a[1]^a[2], a[0]&a[1]&~a[2]}; endmodule
module t13(input clk, input signed [3:0] a, output [7:0] y, e); wire [7:0] w; buf b(w[0],w[1],a[0]); nand n(w[2],a[1],a[2]); xnor x(w[3],a[1],a[2]); nor o(w[4],a[3],a[2]); assign w[7:5]=0; assign y=w; assign e={~(a[3]|a[2]),~(a[1]^a[2]),~(a[1]&a[2]),a[0],a[0]}; endmodule
primitive mx(o,s,a,b); output o; input s,a,b; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; endtable endprimitive
module t14(input clk, input [3:0] a, output [7:0] y, e); mx m(y[0],a[0],a[1],a[2]); assign y[7:1]=0; assign e=a[0]?a[2]:a[1]; endmodule
interface bi; logic [3:0] d; logic v; modport m(output d,v); modport s(input d,v); endinterface
module src(bi.m b, input [3:0] a); assign b.d=a; assign b.v=^a; endmodule
module dst(bi.s b, output [7:0] y); assign y={b.v,b.d}; endmodule
module t15(input clk, input [3:0] a, output [7:0] y, e); bi b[2](); wire [7:0] y0,y1; for (genvar i=0;i<2;i++) src s(b[i],a+i); dst d0(b[0],y0); dst d1(b[1],y1); assign y=y0-y1; wire [3:0] k=a+1; assign e={3'b0,^a,a}-{3'b0,^k,k}; endmodule
module t16(input clk, input [3:0] a, output [7:0] y, e); tri0 [3:0] w; tri1 [3:0] v; assign y={v,w}; assign e=8'hf0; endmodule
module t17(input clk, input [3:0] a, output [7:0] y, e); logic signed [3:0] s; assign s=a; assign y={{4{s[3]}},s} - s; assign e=0; endmodule
module t18(input clk, input [3:0] a, output [7:0] y, e); let mx(p,q)= p>q ? p : q; assign y=mx(a,4'd5); assign e=a>5?a:5; endmodule
`define SQ(x) ((x)*(x))
module t19(input clk, input [3:0] a, output [7:0] y, e); assign y=`SQ(a+1); wire [7:0] k=a+1; assign e=k*k; endmodule
module t20(input clk, input [3:0] a, output [7:0] y, e); struct packed signed {logic [3:0] h; logic [3:0] l;} s; assign s={a,4'd3}; assign y=s>>>2; assign e={{2{a[3]}},a,2'b00}; endmodule
module t21(input clk, input [3:0] a, output [7:0] y, e); logic [7:0] q; always_ff @(posedge clk) begin q[a[2:0]]<=a[3]; q[0]<=1; end assign y=q; logic [7:0] r=0; always @(posedge clk) begin r = (r & ~(8'd1<<a[2:0])) | (a[3]<<a[2:0]); r[0]=1; end assign e=r; endmodule
