module rr_two(input clk, input [3:0][3:0] rq, input [3:0][1:0] p, output logic [3:0] g);
always_comb for (int i = 0; i < 4; i++) begin g[i] = 0; for (int j = 0; j < 2; j++) begin automatic int k = (j + p[i]) % 4; if (rq[i][k]) g[i] = 1; end end
endmodule
