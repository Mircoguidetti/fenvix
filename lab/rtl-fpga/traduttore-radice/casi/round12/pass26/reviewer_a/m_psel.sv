module psel(input clk, input [3:0] rq, output logic [3:0] g); always_comb begin g = '0; for (int k = 0; k < 4; k++) if (rq[k]) begin g[k] = 1; break; end end endmodule
