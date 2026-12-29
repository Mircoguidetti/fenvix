package p; typedef struct packed { logic [7:0] a; logic [7:0] b; logic c; } s_t; endpackage
module t import p::*; (input logic [7:0] x, output logic [7:0] y); s_t s; always_comb begin s.a = x + 1; s.b = s.a ^ 8'h3; s.c = ^s.b; end assign y = s.c ? s.b : s.a; endmodule
