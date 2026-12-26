package p1; localparam int W = 8; typedef logic [W-1:0] w_t; typedef enum logic [1:0] {IDLE, RUN} st_t; endpackage
package p2; import p1::*; export p1::*; localparam int D = W * 2; function automatic w_t inc(input w_t x); return x + 1; endfunction endpackage
module x7 import p2::*; #(parameter int Q = D)(input clk, input w_t d, output w_t o, output e1); st_t s; always_ff @(posedge clk) case (s) IDLE: s <= RUN; RUN: s <= IDLE; default: s <= IDLE; endcase assign o = inc(d) + s; assign e1 = Q != 16; endmodule
