package p; typedef enum logic [1:0] {NOP, ADD} op_t; typedef struct packed {op_t op; logic [7:0] v;} st_t; endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
import p::*; st_t x; assign x = '{op: ADD, v: a}; assign o = x; assign e = {2'b01, a};
endmodule
