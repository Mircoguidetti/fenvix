package p18; typedef enum logic [2:0] {I = 3'b001, R = 3'b010, D = 3'b100} s_t; endpackage
module m18 import p18::*; (input clk, rst_n, go, ack, output s_t s, output logic busy); // one-hot machine with an illegal state branch
s_t n; always_comb begin n = s; unique case (s) I: if (go) n = R; R: if (ack) n = D; D: n = go ? R : I; default: n = I; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= I; else s <= n; assign busy = s != I; endmodule
