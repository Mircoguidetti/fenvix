
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic [15:0] h, l;} s;} u_t; u_t u; always_ff @(posedge clk) if (en) u.w <= a; else u.b[i[1:0]] <= b[7:0]; assign y = u.s.h;
endmodule
