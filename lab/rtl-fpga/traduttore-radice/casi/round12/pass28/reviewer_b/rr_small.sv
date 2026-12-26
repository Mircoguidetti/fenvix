module rr_small(input clk, input [3:0] rq, input [1:0] p, output logic [3:0] g);
always_comb begin g = 0; for (int j = 0; j < 4; j++) begin automatic int k = (j + p) % 4; if (rq[k]) begin g[k] = 1; break; end end end
endmodule
