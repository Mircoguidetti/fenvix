// clocked allocator: all writes blocking in arrays local to always_ff, arrays reset in the middle, break/continue, functions writing arrays
module f01 #(parameter int N = 8, K = 4) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][2:0] t, input logic [N-1:0][3:0] sz, output logic [N-1:0] g, output logic [K-1:0][5:0] lvl, output logic err);
  logic [5:0] cr [N]; logic [2:0] base;
  function automatic logic fits(input logic [5:0] c [N], input logic [2:0] i, input logic [3:0] s); return c[i] >= 6'(s); endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < N; i++) cr[i] <= 6'd40; base <= 0; g <= '0; err <= 0; end
    else begin automatic logic [5:0] c [N]; automatic int cnt = 0; automatic logic [N-1:0] gg = '0; automatic logic hit [N][K]; c = cr; hit = '{default: 0}; err <= 0;
      for (int k = 0; k < N; k++) begin automatic logic [2:0] i = 3'(base + k); if (!v[i]) continue; if (cnt >= K) break; if (!fits(c, t[i], sz[i])) begin if (sz[i] == 15) begin c = cr; gg = '0; cnt = 0; hit = '{default: 0}; err <= 1; break; end continue; end
        c[t[i]] -= 6'(sz[i]); gg[i] = 1; hit[t[i]][cnt[1:0]] = 1; cnt++; if (hit[t[i]][0] && hit[3'(t[i] ^ 1)][1]) c[t[i]][0] = 1; end
      for (int i = 0; i < N; i++) if (c[i] < 40) c[i]++; cr <= c; g <= gg; base <= base + 3'(cnt); end
  assign lvl = {cr[3], cr[2], cr[1], cr[0]};
endmodule
