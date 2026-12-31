// true dual port memory with byte enables, the loop on the bytes outside, the two ports inside
module t53 #(parameter int D = `ifdef SZ `SZ `else 1024 `endif, B = 4) (input logic clk, input logic wa, wb, input logic [$clog2(D)-1:0] a, b, input logic [B-1:0] ba, bb, input logic [8*B-1:0] da, db, output logic [8*B-1:0] qa, qb);
  logic [8*B-1:0] m [D];
  always_ff @(posedge clk) begin for (int i = 0; i < B; i++) begin if (wa && ba[i]) m[a][8*i +: 8] <= da[8*i +: 8]; if (wb && bb[i]) m[b][8*i +: 8] <= db[8*i +: 8]; end qa <= m[a]; qb <= m[b]; end
endmodule
