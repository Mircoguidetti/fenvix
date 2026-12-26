module m1 #(parameter F = 2.0)(input [7:0] a, output [15:0] y); localparam integer K = F/4*8; assign y=a*K; endmodule
module m2 #(parameter signed P = 5)(input [7:0] a, output [15:0] y); assign y = P; endmodule
module m3 #(parameter P = 5, parameter Q = P)(input [7:0] a, output [15:0] y, z); assign y = {P,1'b1}; assign z={Q,1'b1}; endmodule
module t_realdef(input clk, input [7:0] a, output [15:0] y1,y2,y3); m1 u1(a,y1); m1 #(.F(2)) u2(a,y2); m1 #(.F(3)) u3(a,y3); endmodule
module t_sgnpar(input clk, input [7:0] a, output [15:0] y1,y2,y3,y4); m2 u1(a,y1); m2 #(.P(4'd15)) u2(a,y2); m2 #(.P(4'd5)) u3(a,y3); m2 #(.P(8'hff)) u4(a,y4); endmodule
module t_chain(input clk, input [7:0] a, output [15:0] y1,z1,y2,z2,y3,z3); m3 u1(a,y1,z1); m3 #(.P(8'd5)) u2(a,y2,z2); m3 #(.P(4'd9)) u3(a,y3,z3); endmodule
module t_lparw(input clk, input [7:0] a, output [15:0] y,z,w,v); localparam A = 4'd15 + 4'd1; localparam B = 8'hff << 1; localparam signed C = 4'd15; localparam D = ~4'd0; assign y=A+a; assign z=B; assign w=C; assign v=D+a; endmodule
module t_lparw2(input clk, input [7:0] a, output [15:0] y,z,w,v); localparam A = -4'd1; localparam B = 4'd9 * 4'd2 / 2; localparam C = 1 ? 4'sd7+4'sd1 : 8'd0; localparam D = {4{1'b1}} + 1'b1; assign y=A; assign z=B; assign w=C; assign v=D; endmodule
module t_lpart(input clk, input [7:0] a, output [15:0] y,z,w,v); localparam [15:0] A = 4'd15 + 4'd1; localparam int B = 8'hff << 1; localparam logic [7:0] C = -4'sd3; localparam [15:0] D = ~4'd0; assign y=A+a; assign z=B; assign w=C; assign v=D+a; endmodule
module t_unspk(input clk, input [7:0] a, output [15:0] y,z); parameter [3:0] A [0:1] = '{4'd3, 4'd4+4'd13}; localparam B = $clog2(9)+1; localparam C = $bits(a)-1; assign y=A[1]; assign z=B*C-20; endmodule
module t_genpar(input clk, input [7:0] a, output [31:0] y); genvar i; generate for(i=0;i<4;i=i+1) begin: g localparam [2:0] L = i*3; localparam M = i-2; assign y[8*i+:8] = (L > 3'd4 ? a : 0) + M + (i-2 < 0); end endgenerate endmodule
module t_enumpar(input clk, input [7:0] a, output [15:0] y); typedef enum {X=-2,Y,Z,W=7} e; localparam P = W; localparam e Q = Y; assign y=P*2+Q+a; endmodule
