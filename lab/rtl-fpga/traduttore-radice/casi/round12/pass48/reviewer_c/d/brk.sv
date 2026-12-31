// loops with several exits under resets and elses, conditions that change inside the loop
module t #(parameter N = 6) (input logic clk, rst, en, md, input logic [2:0] last, st, lim, input logic [N-1:0] rq, bk, input logic [N-1:0][7:0] a, output logic [N-1:0][7:0] q, r, output logic [7:0] s, x, output logic [N-1:0] g);
  logic [7:0] m [N]; logic [2:0] cr;
  always_ff @(posedge clk) begin
    if (rst) begin for (int i = 0; i < N; i++) begin if (i > last) break; m[i] <= '0; if (bk[i]) break; end s <= '0; end
    else begin s <= '0; for (int i = 0; i < N; i++) begin if (i > last) break; if (md) begin if (i < st) continue; end else if (i == lim) break; m[i] <= m[i] + a[i]; s <= a[i]; if (en && rq[i]) break; end end
    if (!rst) begin for (int i = 0; i < N; i++) begin if (!(i <= last)) begin q[i] <= 8'(i); break; end q[i] <= a[i]; if (!en) if (rq[i]) begin q[i] <= ~a[i]; if (!md) break; end end end
    else if (en) for (int i = N-1; i >= 0; i--) begin if (i < last) break; q[i] <= '1; end
  end
  always_comb begin automatic logic [2:0] k = st; automatic logic f = 1'b0; r = '0; g = '0; x = '0;
    for (int i = 0; i < N; i++) begin if (f) break; if (k >= N) begin k = 0; if (md) f = 1'b1; end if (f && en) break; if (rq[k]) begin g[k] = 1'b1; x = a[k]; if (md || k == lim) f = 1'b1; end r[i] = a[k] ^ {8{f}}; k = k + 3'd1; end end
  always_ff @(posedge clk) if (rst) cr <= 0; else for (int i = 0; i < 4; i++) begin if (cr == lim) break; if (rq[i]) begin cr <= cr + 1; break; end else if (md) cr <= '0; end
endmodule
