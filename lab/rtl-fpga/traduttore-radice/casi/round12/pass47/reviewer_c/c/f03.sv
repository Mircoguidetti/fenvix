// signed index with offsets, window buffers [-K:K], descending/ascending mix, struct with arrays
package gg; typedef struct packed {logic [3:0][1:0][4:0] a; logic signed [6:0] b; logic [0:2] c;} s_t; endpackage
module f03 import gg::*; (input logic clk, rst, input logic signed [7:0] x, input logic signed [2:0] off, input s_t i, input logic [1:0] p, input logic o, output logic signed [15:0] y, output s_t z, output logic signed [7:0] tap);
  logic signed [7:0] w [-4:4]; s_t [2:0] st; logic [1:0] k;
  always_ff @(posedge clk) if (rst) begin foreach (w[j]) w[j] <= '0; st <= '0; k <= 0; y <= 0; end else begin for (int j = -4; j < 4; j++) w[j] <= w[j+1]; w[4] <= x; k <= k == 2 ? 0 : k + 1; st[k] <= i; st[k].a[p][o] <= i.b[4:0]; if (i.c[1]) st[k].b <= -i.b; begin automatic logic signed [15:0] t = 0; for (int j = -4; j <= 4; j++) t += w[j] * (j < 0 ? -j : j); y <= t; end end
  assign tap = w[off]; assign z = st[k];
endmodule
