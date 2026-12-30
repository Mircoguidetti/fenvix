module t(input clk, rst, input [15:0][15:0] rq, output logic [15:0][15:0] g); // the first row changes too
logic [3:0] p; logic gr [16][16], rb [16], cb [16];
always_comb begin for (int i = 0; i < 16; i++) begin rb[i] = 0; cb[i] = 0; for (int j = 0; j < 16; j++) gr[i][j] = 0; end
 for (int w = 0; w < 16; w++) for (int n = 0; n < 16; n++) begin automatic logic [3:0] i, j; i = p + 4'(n); j = 4'(w) - 4'(n); if (rq[i][j] && !rb[i] && !cb[j]) begin gr[i][j] = 1; rb[i] = 1; cb[j] = 1; end end end
always_ff @(posedge clk) begin p <= rst ? 0 : p + 1; for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) g[i][j] <= gr[i][j]; end
endmodule
