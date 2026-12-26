interface iu #(parameter P=0)(input logic c); logic [31:0] a; assign a={8'h1,P}; logic [7:0] n; assign n=$bits(P); endinterface
interface id #(parameter logic [0:3] SEL=0, parameter logic [15:0] D=0)(input logic c); logic [3:0] s; assign s={SEL[0],SEL[1],SEL[2],SEL[3]}; logic [15:0] d; assign d=D; endinterface
module mu #(parameter P=0)(output [31:0] a); assign a={8'h1,P}; endmodule
module t_r1(input c, output [31:0] y1,e1); mu #(8'h20+8'h20) u(y1); assign e1=16'h0140; endmodule
module t_r2(input c, output [31:0] y1,e1); iu #(8'h20+8'h20) u(c); assign y1=u.a; assign e1=16'h0140; endmodule
module t_r3(input c, output [3:0] y1,e1, output [15:0] y2,e2); id #(.SEL('{1,0,1,0}),.D(8'd200+8'd100)) u(c); assign y1=u.s; assign e1=4'b1010; assign y2=u.d; assign e2=300; endmodule
module t_r4(input c, input [7:0] a, output [31:0] y1,e1,y2,e2); iu #(8'h20) u(c); assign y1=u.a; assign e1=16'h0120; assign y2=0; assign e2=0; endmodule
module t_r5(input c, output [31:0] y1,e1); mu #(-8'sd2) u(y1); assign e1=16'h01fe; endmodule
module t_r6(input c, output [31:0] y1,e1); iu #(-8'sd2) u(c); assign y1=u.a; assign e1=16'h01fe; endmodule
module t_r7(input c, output [31:0] y1,e1); mu #(16'h1234) u(y1); assign e1=24'h011234; endmodule
