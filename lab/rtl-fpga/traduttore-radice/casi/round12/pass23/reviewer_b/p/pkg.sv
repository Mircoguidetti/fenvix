package p; typedef enum logic [1:0] {IDLE,RUN,DONE=3} st; localparam int N=3; function automatic st nx(st s); case(s) IDLE: return RUN; RUN: return DONE; default: return IDLE; endcase endfunction endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import p::*; st s; logic [1:0] z; always_ff @(posedge clk) if (rst) s<=IDLE; else if (a[0]) s<=nx(s); always_ff @(posedge clk) if (rst) z<=0; else if (a[0]) z<= z==0?1:z==1?3:0; assign y={s,p::N}; assign r={z,32'd3};

endmodule
