module t(input clk, we, input [5:0] wa, ra, input [31:0] wd, input [38:0] flip, output logic [31:0] rd, output logic sbe, dbe);
  function automatic logic [6:0] enc(logic [31:0] d); logic [6:0] c; int p; c = 0; p = 3; for (int i = 0; i < 32; i++) begin while ((p & (p - 1)) == 0) p++; for (int b = 0; b < 6; b++) if (p[b]) c[b] ^= d[i]; p++; end c[6] = ^d ^ ^c[5:0]; return c; endfunction
  function automatic logic [31:0] fix(logic [31:0] d, logic [5:0] s); int p; p = 3; fix = d; for (int i = 0; i < 32; i++) begin while ((p & (p - 1)) == 0) p++; if (s == p[5:0]) fix[i] = !d[i]; p++; end endfunction
  logic [38:0] m [64], q; always_ff @(posedge clk) begin if (we) m[wa] <= {enc(wd), wd} ^ flip; q <= m[ra]; end
  logic [6:0] s; always_comb begin s = enc(q[31:0]) ^ q[38:32]; s[6] = ^q; sbe = s[6]; dbe = !s[6] && s[5:0] != 0; rd = sbe ? fix(q[31:0], s[5:0]) : q[31:0]; end
endmodule
