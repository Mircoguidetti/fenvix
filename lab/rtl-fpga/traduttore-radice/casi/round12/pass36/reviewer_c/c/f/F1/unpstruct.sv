package p; typedef struct { logic [7:0] a; logic [3:0] b; logic v; } s_t; endpackage
module t import p::*; (input logic clk, input logic [7:0] a, input logic [3:0] b, output logic [7:0] y); s_t s, n; always_comb begin n = s; n.a = a; if (b[0]) n.b = b; n.v = ^a; end always_ff @(posedge clk) s <= n; assign y = s.v ? s.a : {4'b0, s.b}; endmodule
