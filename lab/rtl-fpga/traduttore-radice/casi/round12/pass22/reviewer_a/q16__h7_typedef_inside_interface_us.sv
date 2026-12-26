// h7 typedef inside interface used outside
interface i_t; typedef struct packed {logic [3:0] a; logic [3:0] b;} s_t; s_t d; endinterface
module c(i_t p, output [7:0] o); typedef p.s_t my_t; my_t x; assign x = p.d; assign o = x.a; endmodule
module t(input [7:0] a, output [7:0] g, h); i_t i(); assign i.d = a; c u(i, g); assign h = a[7:4]; endmodule
