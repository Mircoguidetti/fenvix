package p; typedef struct packed {logic v; logic [6:0] d; logic p;} st_t; function automatic st_t mk(input logic [7:0] x, input logic v); st_t r; r = '{v: v, d: x[7:1], p: ^x}; return r; endfunction endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
import p::*; assign o = mk(a, b[0]); assign e = {b[0], a[7:1], ^a};
endmodule
