module sub #(parameter W=4)(input [W-1:0] a, output [W-1:0] o); assign o = ~a; endmodule
module t1(input clk, input [15:0] a, output [15:0] y, e); sub u[3:0](.a(a),.o(y)); assign e=~a; endmodule
module t2(input clk, input [15:0] a, output [15:0] y, e); sub u[0:3](.a(a),.o(y)); assign e=~a; endmodule
module inc #(parameter I=0)(input [3:0] a, output [3:0] o); assign o = a + I; endmodule
module t3(input clk, input [15:0] a, output [15:0] y, e); inc #(3) u[3:0](.a(a[3:0]),.o(y)); wire [3:0] z=a[3:0]+3; assign e={4{z}}; endmodule
module t4(input clk, input [15:0] a, output [15:0] y, e); localparam K=5; generate case (K) 1,2: assign y=1; 5: assign y=2; default: assign y=3; endcase endgenerate assign e=2; endmodule
module t5(input clk, input [15:0] a, output [15:0] y, e); localparam [2:0] K=5; generate case (K) 3'b1?1: assign y=1; 4'd5: assign y=2; default: assign y=3; endcase endgenerate assign e=2; endmodule
module t6(input clk, input [15:0] a, output [15:0] y, e); localparam signed [2:0] K=-1; generate if (K < 0) assign y=1; else assign y=2; endgenerate assign e=1; endmodule
module t7(input clk, input [15:0] a, output [15:0] y, e); localparam [2:0] K=3; generate if (K - 4 < 0) assign y=1; else assign y=2; endgenerate assign e=2; endmodule
module t8(input clk, input [15:0] a, output [15:0] y, e); localparam P = 3 - 4'd4; assign y=P; assign e=16'hffff; endmodule
module t9(input clk, input [15:0] a, output [15:0] y, e); localparam P = 4'd3 - 4'd4; assign y=P; assign e=15; endmodule
module t10(input clk, input [15:0] a, output [15:0] y, e); localparam [15:0] P = 4'd9 + 4'd9; assign y=P; assign e=18; endmodule
module t11(input clk, input [15:0] a, output [15:0] y, e); localparam P = 4'd9 + 4'd9; assign y=P; assign e=2; endmodule
module t12(input clk, input [15:0] a, output [15:0] y, e); localparam P = (4'd9 + 4'd9) >> 1; localparam [15:0] Q=(4'd9 + 4'd9) >> 1; assign y={P,8'(Q)}; assign e={8'd1,8'd9}; endmodule
module t13(input clk, input [15:0] a, output [15:0] y, e); generate if ((4'd9 + 4'd9) == 18) assign y=1; else assign y=2; endgenerate assign e=1; endmodule
module t14(input clk, input [15:0] a, output [15:0] y, e); generate if ((4'd9 + 4'd9) == 5'd18) assign y=1; else assign y=2; endgenerate assign e=1; endmodule
module t15(input clk, input [15:0] a, output [15:0] y, e); generate if ((4'd9 + 4'd9) == 4'd2) assign y=1; else assign y=2; endgenerate assign e=1; endmodule
module t16(input clk, input [15:0] a, output [15:0] y, e); wire [4'd8+4'd9-1:0] w = a; assign y=$bits(w); assign e=1; endmodule
module t17(input clk, input [15:0] a, output [15:0] y, e); localparam W=$clog2(5); localparam D=1<<W; logic [W-1:0] c; assign c=a; assign y={c,4'(D)}; assign e={a[2:0],4'd8}; endmodule
module t18(input clk, input [15:0] a, output [15:0] y, e); localparam real R=2.5; localparam int I=R; localparam int J=R*3; assign y={8'(I),8'(J)}; assign e={8'd3,8'd8}; endmodule
module t19(input clk, input [15:0] a, output [15:0] y, e); localparam int J=100/3.0; localparam K = 7/2*2.0; assign y={8'(J),8'(int'(K))}; assign e={8'd33,8'd6}; endmodule
module t20(input clk, input [15:0] a, output [15:0] y, e); localparam int J=$rtoi(2.7); localparam int K = $ceil(100.0/30.0); localparam int L=int'(3.5); assign y={4'(J),4'(K),4'(L)}; assign e={4'd2,4'd4,4'd4}; endmodule
module t21(input clk, input [15:0] a, output [15:0] y, e); generate genvar i; for(i=7;i>=0;i=i-1) begin:g assign y[i]=a[7-i]; end endgenerate assign y[15:8]=0; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t22(input clk, input [15:0] a, output [15:0] y, e); generate genvar i; for(i=1;i<16;i=i*2) begin:g assign y[i]=a[i]; end endgenerate assign {y[0],y[3],y[7:5],y[15:9]}=0; assign e=a&16'h0116; endmodule
module sw #(parameter [7:0] P=1, Q=P+1)(output [15:0] y); assign y={P,Q}; endmodule
module t23(input clk, input [15:0] a, output [15:0] y, e); sw #(.P(255)) u(y); assign e=16'hff00; endmodule
module sw2 #(parameter [7:0] P=1, parameter Q=P+1)(output [15:0] y); assign y=Q; endmodule
module t24(input clk, input [15:0] a, output [15:0] y, e); sw2 #(.P(255)) u(y); assign e=16'h100; endmodule
module sw3 #(parameter [7:0] P=1, parameter Q=P+8'd1)(output [15:0] y); assign y=Q; endmodule
module t25(input clk, input [15:0] a, output [15:0] y, e); sw3 #(.P(255)) u(y); assign e=16'h0; endmodule
module ty #(parameter type T=logic [7:0])(input [15:0] a, output [15:0] y); T x; assign x=a; assign y=x; endmodule
module t26(input clk, input [15:0] a, output [15:0] y, e); ty #(.T(byte)) u(a,y); assign e={{8{a[7]}},a[7:0]}; endmodule
module t27(input clk, input [15:0] a, output [15:0] y, e); typedef logic signed [7:0] q; ty #(.T(q)) u(a,y); assign e={{8{a[7]}},a[7:0]}; endmodule
module tb2 #(parameter type T=bit signed [7:0])(input [15:0] a, output [15:0] y); T x; assign x=a; assign y=x; endmodule
module t28(input clk, input [15:0] a, output [15:0] y, e); tb2 #(.T(bit [7:0])) u(a,y); assign e={8'h0,a[7:0]}; endmodule
module tb3 #(parameter type T=int)(input [15:0] a, output [15:0] y); T x; assign x=-a; assign y=(x>>>4)<0; endmodule
module t29(input clk, input [15:0] a, output [15:0] y, e); tb3 #(.T(int unsigned)) u(a,y); assign e=0; endmodule
module t30(input clk, input [15:0] a, output [15:0] y, e); typedef struct packed {logic [3:0] a, b;} s1; typedef struct packed {logic [3:0] b, a;} s2; tq #(.T(s2)) u(a,y); assign e=a[3:0]; endmodule
typedef struct packed {logic [3:0] a, b;} s1g;
module tq #(parameter type T=s1g)(input [15:0] a, output [15:0] y); T x; assign x=a; assign y=x.a; endmodule
module tpa #(parameter int A [2]='{1,2})(output [15:0] y); assign y={8'(A[0]),8'(A[1])}; endmodule
module t31(input clk, input [15:0] a, output [15:0] y, e); tpa #(.A('{2,1})) u(y); assign e=16'h201; endmodule
module t32(input clk, input [15:0] a, output [15:0] y, e); wire [15:0] z,k; tpa #(.A('{2,1})) u(z); tpa #(.A('{3,1})) v(k); assign y=z+k; assign e=16'h502; endmodule
