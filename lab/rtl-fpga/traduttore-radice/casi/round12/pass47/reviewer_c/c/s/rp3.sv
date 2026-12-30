module rp3 #(parameter int P = 5) (input logic clk, input logic [2:0] ro, input logic [P-1:0][P-1:0] rq, output logic [P-1:0] g, output logic v);
  always_comb begin logic [2:0] pp; logic [P-1:0] used; g = '0; used = '0; v = 0; for (int o = 0; o < P; o++) for (int i = 0; i < P; i++) begin pp = 3'((int'(ro) + i) % P); if (!used[pp] && rq[pp][o]) begin g[o] = 1; used[pp] = 1; end end v = |used; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
