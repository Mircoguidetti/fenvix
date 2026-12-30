module t(input clk, rst, input [15:0][15:0] rq, output logic [15:0][15:0] g);
// the same allocator, in one clocked process with its own work variables
logic [3:0] p; 
always_ff @(posedge clk) begin automatic logic gr [16][16]; automatic logic rb [16], cb [16]; for (int i = 0; i < 16; i++) begin rb[i] = 0; cb[i] = 0; for (int j = 0; j < 16; j++) gr[i][j] = 0; end
 for (int w = 0; w < 16; w++) for (int i = 0; i < 16; i++) begin automatic logic [3:0] j; j = p + 4'(w) - 4'(i); if (rq[i][j] && !rb[i] && !cb[j]) begin gr[i][j] = 1; rb[i] = 1; cb[j] = 1; end end
 p <= rst ? 0 : p + 1; for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) g[i][j] <= gr[i][j]; end
endmodule
