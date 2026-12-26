package pz; localparam logic [7:0] M=8'h0f; localparam logic signed [3:0] S=-3; localparam SU=8'hf0; typedef struct packed {logic [7:0] w; logic signed [3:0] d;} c_t; localparam c_t C='{w:8'hf0,d:-2}; typedef enum logic [3:0] {E1=9,E2=10} e_t; endpackage
module ut #(parameter P=0)(output [31:0] a,b,c,d); assign a=P; assign b={8'h1,P}; assign c=~P; assign d=$bits(P); endmodule
module t_q1(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::M) u(y1,y2,y3,y4); assign e1=15; assign e2=16'h010f; assign e3=32'hfffffff0; assign e4=8; endmodule
module t_q2(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(~pz::M) u(y1,y2,y3,y4); assign e1=8'hf0; assign e2=16'h01f0; assign e3=32'hffffff0f; assign e4=8; endmodule
module t_q3(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::S) u(y1,y2,y3,y4); assign e1=-3; assign e2=12'h01d; assign e3=2; assign e4=4; endmodule
module t_q4(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::C.w) u(y1,y2,y3,y4); assign e1=8'hf0; assign e2=16'h01f0; assign e3=32'hffffff0f; assign e4=8; endmodule
module t_q5(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::C.d) u(y1,y2,y3,y4); assign e1=-2; assign e2=12'h01e; assign e3=1; assign e4=4; endmodule
module t_q6(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::E2) u(y1,y2,y3,y4); assign e1=10; assign e2=12'h01a; assign e3=~10; assign e4=4; endmodule
module t_q7(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::M+pz::SU) u(y1,y2,y3,y4); assign e1=8'hff; assign e2=16'h01ff; assign e3=~255; assign e4=8; endmodule
module t_q8(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::M+pz::M) u(y1,y2,y3,y4); assign e1=30; assign e2=16'h011e; assign e3=~30; assign e4=8; endmodule
module t_q9(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(pz::SU+8'h20) u(y1,y2,y3,y4); assign e1=16; assign e2=16'h0110; assign e3=~16; assign e4=8; endmodule
module t_qa(output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); ut #(.P({pz::M,pz::M})) u(y1,y2,y3,y4); assign e1=16'h0f0f; assign e2=24'h010f0f; assign e3=~32'h0f0f; assign e4=16; endmodule
module u2 #(parameter W=8, parameter P=W+1)(output [31:0] a); assign a=$bits(P); endmodule
module t_qb(output [31:0] y1,e1); u2 #(4'd3) u(y1); assign e1=32; endmodule
