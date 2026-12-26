package pk; typedef enum logic [1:0] {ADD,SUB,XR} op_e; typedef struct packed {op_e op; logic [7:0] x,y;} req_t; typedef struct packed {logic [7:0] r; logic z;} rsp_t; function automatic rsp_t ex(req_t q); rsp_t o; unique case (q.op) ADD: o.r=q.x+q.y; SUB: o.r=q.x-q.y; XR: o.r=q.x^q.y; default: o.r='x; endcase o.z=o.r==0; return o; endfunction endpackage
module alu import pk::*; (input clk, input req_t i, output rsp_t o); always_ff @(posedge clk) o<=ex(i); endmodule
module t(input clk, input [17:0] a, output [8:0] y); pk::rsp_t r; alu u(.clk, .i(pk::req_t'(a)), .o(r)); assign y=r; endmodule
