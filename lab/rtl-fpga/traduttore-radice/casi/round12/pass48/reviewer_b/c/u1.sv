// loops with break and nested functions, blocking arrays in clocked process: allocator with free list
module t(input clk, rst, input [1:0] req, input [1:0] rel, input [1:0][2:0] rtag, output logic [1:0] ok, output logic [1:0][2:0] tag, output logic [3:0] nfree, input [2:0] lim, output logic [7:0] uo);
  logic used [8]; logic [2:0] lru [8];
  function automatic logic [3:0] find(input logic u[8], input logic [2:0] from); find = 4'd8; for (int i=0;i<8;i++) begin if (u[3'(from+i)]) continue; if (i > int'(lim)) return 4'd9; find = {1'b0, 3'(from+i)}; break; end endfunction
  always_ff @(posedge clk) if (rst) begin foreach (used[i]) begin used[i] = 0; lru[i] = 3'(i); end ok <= '0; tag <= '0; end
    else begin automatic logic [3:0] f; for (int p=0;p<2;p++) begin
        if (rel[p]) begin used[rtag[p]] = 1'b0; for (int j=0;j<7;j++) if (lru[j]==rtag[p]) begin automatic logic [2:0] x = lru[j]; lru[j] = lru[j+1]; lru[j+1] = x; end end end
      for (int p=0;p<2;p++) begin ok[p] <= 0; if (req[p]) begin f = find(used, lru[p]); if (!f[3]) begin used[f[2:0]] = 1; ok[p] <= 1; tag[p] <= f[2:0]; lru[7] = f[2:0]; end end end end
  always_comb begin nfree = 0; foreach (used[i]) begin nfree += 4'(!used[i]); uo[i] = used[i]; end end
endmodule
