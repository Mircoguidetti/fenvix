typedef struct packed { int unsigned b, s; } rg_t; module dc #(parameter rg_t R [3] = '{default: '0}) (input logic [15:0] x, output logic [2:0] h); for (genvar i = 0; i < 3; i++) assign h[i] = x >= R[i].b && x < R[i].b + R[i].s; endmodule
module par_struct_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [2:0] h; dc #('{'{0, 16}, '{256, 512}, '{4096, 100}}) u (d, h); assign y = 16'(h);
endmodule
