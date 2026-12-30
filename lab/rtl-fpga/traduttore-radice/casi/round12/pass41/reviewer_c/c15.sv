// 2 designs in one top: PE grid w/ if inside loops + scratchpad + icg + sync of status, all put together, parameters from above
package cfgp; typedef struct packed {int unsigned R, C, D;} cfg_t; localparam cfg_t DEF = '{R: 4, C: 4, D: 80}; endpackage
module grid import cfgp::*; #(parameter cfg_t P = DEF, parameter type T = logic signed [15:0]) (input logic clk, rst, en, ld, input logic signed [7:0] a [P.R], input logic signed [7:0] w [P.C], output T s [P.C]);
  logic signed [7:0] h [P.R][P.C+1]; T v [P.R+1][P.C]; logic signed [7:0] k [P.R][P.C];
  always_comb begin for (int r = 0; r < P.R; r++) h[r][0] = a[r]; for (int c = 0; c < P.C; c++) v[0][c] = '0; end
  always_ff @(posedge clk) for (int r = 0; r < P.R; r++) for (int c = 0; c < P.C; c++) if (rst) begin h[r][c+1] <= '0; v[r+1][c] <= '0; k[r][c] <= '0; end else if (ld) k[r][c] <= r == 0 ? w[c] : k[r-1][c]; else if (en) begin h[r][c+1] <= h[r][c]; if (h[r][c] != 0) v[r+1][c] <= v[r][c] + h[r][c] * k[r][c]; else v[r+1][c] <= v[r][c]; end
  assign s = v[P.R];
endmodule
module spad #(parameter D = 80, W = 32) (input logic clk, wen, input logic [W/8-1:0] be, input logic [$clog2(D)-1:0] wa, ra, input logic [W-1:0] wd, output logic [W-1:0] rd);
  logic [W/8-1:0][7:0] m [D]; always_ff @(posedge clk) begin if (wen && wa < D) foreach (be[i]) if (be[i]) m[wa][i] <= wd[8*i +: 8]; rd <= ra < D ? m[ra] : '0; end
endmodule
module c15 import cfgp::*; #(parameter cfg_t P = '{R: 3, C: 4, D: 72}) (input logic clk, rst, te, input logic en, ld, wen, input logic [3:0] be, input logic [6:0] wa, ra, input logic [31:0] wd, output logic signed [15:0] s [P.C], output logic [31:0] rd, output logic any);
  logic signed [7:0] a [P.R], w [P.C]; logic [P.R-1:0][7:0] al; logic q, g; always_latch if (~clk) q <= en | ld | rst | te; assign g = clk & q;
  spad #(.D(P.D)) sp (.*); always_comb begin foreach (w[i]) w[i] = rd[8*i +: 8]; foreach (a[i]) a[i] = al[i]; end
  for (genvar r = 0; r < P.R; r++) begin : sk logic [r:0][7:0] d; always_ff @(posedge g) d <= (r+1)*8'({d, rd[8*r +: 8]}); assign al[r] = d[r]; end
  grid #(.P(P)) u (.clk(g), .*); always_comb begin any = 0; foreach (s[c]) any |= |s[c]; end
endmodule
