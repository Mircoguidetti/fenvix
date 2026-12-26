module ks #(parameter int P=0)(output [15:0] o); assign o=P; endmodule
module kw #(parameter logic [31:0] P=0)(output [31:0] o); assign o=P; endmodule
package pz; localparam logic [7:0] M=8'h0f; localparam logic [3:0] A=3,B=5; localparam logic signed [3:0] S=-3; localparam logic [7:0] U=1; localparam logic [3:0] X=4'b1x00; localparam logic [15:0] BASE=16'hff00; endpackage
module t_n1(output [31:0] y1,e1); kw #(.P(~pz::M)) u(y1); assign e1=32'hfffffff0; endmodule
module t_n2(output [15:0] y1,e1); ks #(.P(pz::A-pz::B)) u(y1); assign e1=16'hfffe; endmodule
module t_n3(output [31:0] y1,e1); kw #(.P(pz::BASE+16'h100)) u(y1); assign e1=32'h10000; endmodule
module t_n4(output [15:0] y1,e1); localparam logic [15:0] K=pz::U+pz::S**2; assign y1=K; assign e1=16'haa; endmodule
module t_n5(output y1,e1); if(pz::X==4'b1000) assign y1=1; else assign y1=0; assign e1=0; endmodule
module t_n6(output [31:0] y1,e1); kw #(.P({<<{pz::M}})) u(y1); assign e1=32'hf0000000; endmodule
module t_n7(output [31:0] y1,e1); localparam logic [7:0] M=8'h0f; kw #(.P(~M)) u(y1); assign e1=32'hfffffff0; endmodule
module t_n8(output [31:0] y1,e1); kw #(.P(-pz::A)) u(y1); assign e1=32'hfffffffd; endmodule
module t_n9(input [7:0] a, output [31:0] y1,e1,y2,e2); localparam logic [31:0] K=~pz::M; assign y1=K; assign e1=32'hfffffff0; assign y2=~pz::M; assign e2=e1; endmodule
module nn(output [31:0] o); parameter logic [31:0] P=0; assign o=P; endmodule
module t_na(output [31:0] y1,e1); nn u(y1); defparam u.P=~pz::M; assign e1=32'hfffffff0; endmodule
interface ifp #(parameter logic [15:0] P=0)(input logic c); logic [15:0] v; assign v=P; endinterface
module t_nb(input c, output [15:0] y1,e1); localparam logic [7:0] B=8'd250; ifp #(.P(B+8'd10)) i(c); assign y1=i.v; assign e1=260; endmodule
