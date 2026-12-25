package gp; typedef struct packed { int w; logic [7:0] k; logic e; } cfg; localparam cfg D = '{w: 5, k: 8'h3c, e: 1}; function automatic cfg mod(cfg c, int w); c.w = w; c.e = ~c.e; return c; endfunction endpackage
module ps #(parameter gp::cfg C = gp::D)(input [15:0] a, output [15:0] y); wire [C.w-1:0] t = a[C.w-1:0]; if (C.e) assign y = 16'(t) + C.k; else assign y = 16'(t) - C.k; endmodule
module g_param_struct(input clk, input [15:0] a, output [15:0] y, z); ps u(a, y); ps #(gp::mod(gp::D, 9)) v(a, z); endmodule
