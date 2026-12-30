// matrix engine front end: tile registers as 8 x 64 rows x 512 bits, row shift in two directions, zero mask, instance of 32 lanes with accumulate; wide concatenations and variable part select on both sides
module a1 (input logic clk, rst_n, input logic we, input logic [2:0] wt, input logic [5:0] wr, input logic [511:0] wd, input logic [63:0] wm, input logic [2:0] ta, tb, input logic st, output logic bsy, output logic [15:0][31:0] res, output logic [5:0] rc);
  logic [511:0] t [512]; logic [511:0] a, b; logic [5:0] r; logic v; logic [3:0] j; 
  always_ff @(posedge clk) begin if (we) for (int i = 0; i < 64; i++) if (wm[i]) t[{wt, wr}][i*8 +: 8] <= wd[i*8 +: 8]; a <= t[{ta, r}]; b <= t[{tb, 2'b0, j}]; end
  function automatic logic signed [31:0] dp4(input logic [31:0] x, y); logic signed [31:0] s; s = '0; for (int i = 0; i < 4; i++) s += 32'($signed(x[8*i +: 8]) * $signed({1'b0, y[8*i +: 8]})); return s; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; bsy <= 0; v <= 0; j <= '0; res <= '0; rc <= '0; end else begin v <= bsy; if (st && !bsy) begin bsy <= 1; r <= '0; j <= '0; end else if (bsy) begin j <= j + 1; if (&j) begin r <= r + 1; if (&r[3:0]) bsy <= 0; end end
     rc <= {r[1:0], j}; if (v) for (int i = 0; i < 16; i++) res[i] <= (rc[3:0] == 0 ? '0 : res[i]) + dp4(a[{rc[3:0], 5'b0} +: 32], b[i*32 +: 32]); end
endmodule
