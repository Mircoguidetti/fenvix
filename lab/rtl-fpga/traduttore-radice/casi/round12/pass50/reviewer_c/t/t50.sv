// true dual port memory with byte enables, both ports in one process
module t50 #(parameter int D = `ifdef SZ `SZ `else 1024 `endif, B = 4) (input logic clk, input logic [1:0] we, input logic [1:0][$clog2(D)-1:0] a, input logic [1:0][B-1:0] be, input logic [1:0][8*B-1:0] d, output logic [1:0][8*B-1:0] q);
  logic [8*B-1:0] m [D];
  always_ff @(posedge clk) for (int p = 0; p < 2; p++) begin if (we[p]) for (int b = 0; b < B; b++) if (be[p][b]) m[a[p]][8*b +: 8] <= d[p][8*b +: 8]; q[p] <= m[a[p]]; end
endmodule
