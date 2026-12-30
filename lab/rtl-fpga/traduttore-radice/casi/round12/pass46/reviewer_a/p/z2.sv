module z2(input clk, input [4:0][5:0] d, input [4:0] v, output logic [4:0][4:0] q);
 logic [4:0][2:0] ds; logic [4:0][4:0] rq;
 function automatic logic [2:0] route(logic [5:0] f); if (f[2:0] > 2) return 3; if (f[2:0] < 2) return 4; if (f[5:3] > 1) return 2; if (f[5:3] < 1) return 1; return 0; endfunction
 always_comb begin rq = '0; for (int i = 0; i < 5; i++) begin ds[i] = d[i][2:0] > 2 ? 3 : d[i][2:0] < 2 ? 4 : d[i][5:3] > 1 ? 2 : 1; if (v[i]) rq[ds[i]][i] = 1; end end
 always_ff @(posedge clk) q <= rq;
endmodule
