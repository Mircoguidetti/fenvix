
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef struct packed {logic [15:0] h, l;} p_t; function automatic p_t sw(input p_t p); return '{h: p.l, l: p.h}; endfunction p_t q; always_ff @(posedge clk) q <= sw(p_t'(a)); assign y = q;
endmodule
