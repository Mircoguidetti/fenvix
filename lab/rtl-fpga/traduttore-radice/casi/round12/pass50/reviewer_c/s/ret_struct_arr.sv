typedef struct packed { logic [2:0] i; logic v; } g_t;
module ret_struct_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic g_t pick(input logic [7:0] r, input logic [2:0] p); pick = '0; for (int k = 7; k >= 0; k--) if (r[3'(p + k)]) pick = '{3'(p + k), 1'b1}; endfunction g_t g [2]; always_comb begin g[0] = pick(d[7:0], a); g[1] = pick(d[7:0] & ~(8'(g[0].v) << g[0].i), a); end assign y = {8'b0, g[1], g[0]};
endmodule
