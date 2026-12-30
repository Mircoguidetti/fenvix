module z4(input clk, input [4:0][15:0] d, input [4:0] v, output logic [4:0][4:0] q);
 logic [4:0][2:0] ds; logic [4:0][4:0] rq;
 function automatic logic [2:0] route(logic [15:0] f); if (f[7:0] > 2) return 3; if (f[7:0] < 2) return 4; if (f[15:8] > 1) return 2; if (f[15:8] < 1) return 1; return 0; endfunction
 always_comb begin rq = '0; for (int i = 0; i < 5; i++) begin ds[i] = d[i][7:0] > 2 ? 3 : d[i][7:0] < 2 ? 4 : d[i][15:8] > 1 ? 2 : 1; if (v[i]) rq[ds[i]][i] = 1; end end
 always_ff @(posedge clk) q <= rq;
endmodule
