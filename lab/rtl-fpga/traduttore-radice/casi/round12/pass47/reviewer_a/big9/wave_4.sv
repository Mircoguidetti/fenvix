module t(input clk, rst, input [3:0][3:0] rq, output logic [3:0][3:0] g);
// the same allocator, in one clocked process with its own work variables
logic [1:0] p; 
always_ff @(posedge clk) begin automatic logic gr [4][4]; automatic logic rb [4], cb [4]; for (int i = 0; i < 4; i++) begin rb[i] = 0; cb[i] = 0; for (int j = 0; j < 4; j++) gr[i][j] = 0; end
 for (int w = 0; w < 4; w++) for (int i = 0; i < 4; i++) begin automatic logic [1:0] j; j = p + 2'(w) - 2'(i); if (rq[i][j] && !rb[i] && !cb[j]) begin gr[i][j] = 1; rb[i] = 1; cb[j] = 1; end end
 p <= rst ? 0 : p + 1; for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) g[i][j] <= gr[i][j]; end
endmodule
