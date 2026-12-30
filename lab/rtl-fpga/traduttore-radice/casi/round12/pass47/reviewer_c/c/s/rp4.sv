module rp4 #(parameter int P = 5) (input logic clk, input logic [P-1:0][2:0] ro, input logic [P-1:0][P-1:0] rq, output logic [P-1:0] gg, output logic v);
  logic g [P][P];
  always_comb begin logic [2:0] pp; logic [P-1:0] used; logic done; g = '{default: '0}; used = '0; for (int o = 0; o < P; o++) begin done = 0; for (int i = 0; i < P; i++) begin pp = 3'((int'(ro[o]) + i) % P); if (!done && !used[pp] && rq[pp][o]) begin g[pp][o] = 1; done = 1; used[pp] = 1; end end end v = |used; for (int i = 0; i < P; i++) gg[i] = g[i][0]; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
