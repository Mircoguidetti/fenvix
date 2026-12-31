
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef struct packed {logic v; logic [6:0] t; logic [23:0] d;} e_t; e_t m [16]; always_ff @(posedge clk) if (rst) for (int k = 0; k < 16; k++) m[k].v <= 0; else if (en) begin m[i].v <= 1; m[i].t <= a[6:0]; m[i].d <= b[23:0]; end assign y = m[j].v ? m[j] : '0;
endmodule
