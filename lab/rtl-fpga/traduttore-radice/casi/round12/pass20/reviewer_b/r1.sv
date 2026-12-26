module t_s1(input [31:0] a, output [31:0] y1,e1,y2,e2,y3,e3,y4,e4); localparam logic [3:0] N=12; logic [N+N:0] v; assign y1=$bits(v); assign e1=9; assign y2={N+N{1'b1}}; assign e2=8'hff; assign y3=a[0+:N+N]; assign e3=a[7:0]; assign y4=a>>N+N; assign e4=a>>8; endmodule
module t_s2(input [31:0] a, output [31:0] y1,e1,output y2,e2,output [31:0] y3,e3,y4,e4); localparam logic [3:0] N=12; assign y1=a[N+N:0]; assign e1=a[8:0]; assign y2=a[N+N]; assign e2=a[8]; assign y3=a<<(N+N); assign e3=a<<8; assign y4=2**(N+N); assign e4=256; endmodule
module t_s3(input [31:0] a, output [31:0] y1,e1,y2,e2,y3,e3); localparam logic [3:0] N=12; logic [7:0] m[32]; always_comb for(int i=0;i<32;i++) m[i]=a+i; assign y1=m[N+N]; assign e1=8'(a+8); logic [N*2'd2-1:0] w; assign y2=$bits(w); assign e2=8; logic q[N+N]; assign y3=$size(q); assign e3=8; endmodule
module t_s4(output [31:0] y1,e1,y2,e2,y3,e3); localparam logic [3:0] N=12; localparam int C=$clog2(N+N); assign y1=C; assign e1=3; localparam int D=$bits(N+N); assign y2=D; assign e2=4; localparam int E=$countones(N+4'd3+4'd1); assign y3=E; assign e3=0; endmodule
module t_s5(input [31:0] a, output [31:0] y1,e1,y2,e2); localparam logic [3:0] N=12; for(genvar i=0;i<N+N;i++) assign y1[i]=a[i]; assign y1[31:24]=0; assign e1=a[23:0]; if((N+N)==24) assign y2=1; else assign y2=0; assign e2=1; endmodule
module t_s6(input [31:0] a, output [31:0] y1,e1,y2,e2); localparam logic [3:0] N=12; if(N+N>4'd9) assign y1=1; else assign y1=0; assign e1=0; case(N+N) 24: assign y2=1; 8: assign y2=2; default: assign y2=3; endcase assign e2=1; endmodule
module rk #(parameter int P=0, parameter logic [7:0] Q=0)(output [31:0] o,p); assign o=P; assign p=Q; endmodule
module t_s7(output [31:0] y1,e1,y2,e2); rk #(2.5,3.5) u(y1,y2); assign e1=3; assign e2=4; endmodule
module t_s8(output [31:0] y1,e1,y2,e2); parameter real F=100.0e6; rk #(.P(F/9600.0/16.0),.Q(int'(F/30.0e6))) u(y1,y2); assign e1=651; assign e2=3; endmodule
module t_s9(output [31:0] y1,e1,y2,e2); rk #(.P(-2.5),.Q(1.0e2*2.6)) u(y1,y2); assign e1=-3; assign e2=4; endmodule
module t_sa(input [3:0] a, output [31:0] y1,e1,y2,e2); localparam logic [3:0] N=12; kidw u(.p(N+N),.q(y1)); assign e1=24; assign y2={2{4'(N+N)}}; assign e2=8'h88; endmodule
module kidw(input [7:0] p, output [31:0] q); assign q=p; endmodule
module t_sb(input clk, input [3:0] a, output [31:0] y1,e1); localparam logic [2:0] D=7; logic [D:0] c; always_ff @(posedge clk) if(c==D+1'b1) c<=0; else c<=c+1; assign y1=c; logic [7:0] d; always_ff @(posedge clk) if(d==8) d<=0; else d<=d+1; assign e1=d; endmodule
module t_sc(input clk, output [31:0] y1,e1); localparam logic [3:0] D=9; logic [D-4'd10:0] c; assign y1=$bits(c); assign e1=16; endmodule
