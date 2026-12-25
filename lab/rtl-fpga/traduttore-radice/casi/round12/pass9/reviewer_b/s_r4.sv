module t(input clk, input [2:0][2:0] rq, input [2:0][1:0] p, output logic [2:0][2:0] g);
  logic hit; logic [1:0] i; always_comb for (int o = 0; o < 3; o++) begin g[o] = '0; hit = 0; for (int k = 0; k < 3; k++) begin i = 2'((3'(p[o]) + 3'(k)) % 3'd3); if (!hit && rq[o][i]) begin hit = 1; g[o][i] = 1; end end end
endmodule
