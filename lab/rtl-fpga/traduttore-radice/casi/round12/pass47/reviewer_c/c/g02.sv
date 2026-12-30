// register file 8R4W with bypass, 64x64, valid bits, struct ports in unpacked arrays
package rf; typedef struct packed {logic en; logic [5:0] a; logic [63:0] d; logic [7:0] be;} w_t; endpackage
module g02 import rf::*; #(parameter int R = 8, W = 4) (input logic clk, rst_n, input logic [R-1:0][5:0] ra, output logic [63:0] rd [R], output logic [R-1:0] rv, input w_t w [W], input logic [63:0] kill);
  logic [63:0] m [64]; logic [63:0] v;
  always_comb for (int r = 0; r < R; r++) begin rd[r] = m[ra[r]]; rv[r] = v[ra[r]]; for (int i = 0; i < W; i++) if (w[i].en && w[i].a == ra[r]) begin for (int b = 0; b < 8; b++) if (w[i].be[b]) rd[r][8*b+:8] = w[i].d[8*b+:8]; rv[r] = 1; end if (ra[r] == 0) rd[r] = '0; end
  always_ff @(posedge clk) for (int i = 0; i < W; i++) if (w[i].en) for (int b = 0; b < 8; b++) if (w[i].be[b]) m[w[i].a][8*b+:8] <= w[i].d[8*b+:8];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= 64'd1; else begin v <= v & ~kill; for (int i = 0; i < W; i++) if (w[i].en) v[w[i].a] <= 1; end
endmodule
