module t(input clk, input [3:0] rq, input [1:0] p, output logic [3:0] g);
  always_comb begin g = 0; for (int k = 0; k < 4; k++) begin automatic int i = (int'(p) + k) % 4; if (rq[i] && g == 0) g[i] = 1; end end
endmodule
