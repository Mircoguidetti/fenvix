package pa; typedef logic [1:0][1:0][3:0] cube; localparam cube C='{default:4'd5}; endpackage
package pb; localparam logic [0:3] V='{1,0,1,0}; endpackage
package pc; localparam logic signed [3:0] S=-3; localparam logic [7:0] U=1; localparam logic [15:0] K=U+S**2; endpackage
package pd; localparam logic [7:0] W=8'h9; localparam bit [3:0] LUT [0:3]='{4'd9,4'd3,4'd1,4'd7}; localparam logic signed [3:0] S=-3; localparam logic [3:0] X=4'b1x00; function automatic logic [0:3] f(); return '{1,0,1,0}; endfunction endpackage
module t_v1(output [15:0] y1,e1); assign y1=pa::C; assign e1=16'h5555; endmodule
module t_v2(output [3:0] y1,e1); assign y1={pb::V[0],pb::V[1],pb::V[2],pb::V[3]}; assign e1=4'b1010; endmodule
module t_v3(output [15:0] y1,e1); assign y1=pc::K; assign e1=16'haa; endmodule
module t_v4(output [3:0] y1,e1); localparam logic [0:3] V=pd::f(); assign y1={V[0],V[1],V[2],V[3]}; assign e1=4'b1010; endmodule
module t_v5(input [3:0] a, output y1,e1); assign y1=(pd::X==4'b1000); assign e1=0; endmodule
module t_v6(input [3:0] a, output [15:0] y1,e1); assign y1=pd::W+pd::S**2; assign e1=16'h9+169; endmodule
module t_v7(output [15:0] y1,e1); import pd::*; localparam logic [15:0] K=W+S**2; assign y1=K; assign e1=16'h9+169; endmodule
module t_v8(output y1,e1,y2,e2); localparam bit K=pd::X==4'b1000; assign y1=K; assign e1=0; if(pd::X!=4'b0000) assign y2=1; else assign y2=0; assign e2=0; endmodule
module pr #(parameter pa::cube C=0)(output [15:0] o); assign o=C; endmodule
module t_v9(output [15:0] y1,e1); pr #(.C('{default:4'd5})) u(y1); assign e1=16'h5555; endmodule
module t_va(output [15:0] y1,e1); localparam logic signed [3:0] S=-3; localparam type t=logic[15:0]; localparam t K=8'd1+S**2; assign y1=K; assign e1=16'haa; endmodule
module t_vb(output [15:0] y1,e1); typedef struct packed {logic signed [3:0] s; logic [7:0] u;} c_t; localparam c_t C='{s:-3,u:1}; localparam logic [15:0] K=C.u+C.s**2; assign y1=K; assign e1=16'haa; endmodule
module t_vc(output [15:0] y1,e1); localparam logic signed [3:0] T[2]='{-3,2}; localparam logic [15:0] K=8'd1+T[0]**2; assign y1=K; assign e1=16'haa; endmodule
module t_vd(output y1,e1); if(pd::S inside {4'd13}) assign y1=1; else assign y1=0; assign e1=1; endmodule
module t_ve(output y1,e1); if(pd::S inside {[8'd0:8'd15]}) assign y1=1; else assign y1=0; assign e1=1; endmodule
module t_vf(output y1,e1); localparam logic signed [3:0] S=-3; if(S inside {[8'd0:8'd15]}) assign y1=1; else assign y1=0; assign e1=1; endmodule
