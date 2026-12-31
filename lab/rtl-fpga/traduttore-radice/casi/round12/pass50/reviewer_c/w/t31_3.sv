`define SZ 3
// vector register file: N x 1024 bits, byte enables, 2 write ports (lanes and bank), 3 read ports, in flops, with bypass
module t31 #(parameter int N = `ifdef SZ `SZ `else 4 `endif, V = 128) (input logic clk, input logic [1:0] we, input logic [1:0][$clog2(N)-1:0] wa, input logic [1:0][V-1:0][7:0] wd, input logic [1:0][V-1:0] be, input logic [2:0][$clog2(N)-1:0] ra, output logic [2:0][V-1:0][7:0] rd);
  logic [V-1:0][7:0] r [N]; always_ff @(posedge clk) for (int p = 0; p < 2; p++) if (we[p]) for (int b = 0; b < V; b++) if (be[p][b]) r[wa[p]][b] <= wd[p][b];
  always_ff @(posedge clk) for (int k = 0; k < 3; k++) for (int b = 0; b < V; b++) rd[k][b] <= (we[1] && be[1][b] && wa[1] == ra[k]) ? wd[1][b] : (we[0] && be[0][b] && wa[0] == ra[k]) ? wd[0][b] : r[ra[k]][b];
endmodule
