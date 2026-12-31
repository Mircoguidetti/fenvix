typedef struct packed { logic v; logic [2:0] st; logic [11:0] p; } ln_t;
module mem_struct (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ln_t m [1024]; ln_t q; always_ff @(posedge clk) begin if (v) m[{a, b, d[3:0]}] <= '{v: 1, st: a, p: e[11:0]}; else if (d[15]) m[{a, b, d[3:0]}].st <= e[2:0]; q <= m[{b, a, d[3:0]}]; end assign y = q;
endmodule
