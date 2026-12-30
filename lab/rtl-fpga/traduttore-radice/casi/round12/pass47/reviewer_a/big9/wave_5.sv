module t(input clk, rst, input [4:0][4:0] rq, output logic [4:0][4:0] g);
// the same allocator, in one clocked process with its own work variables
logic [2:0] p; 
always_ff @(posedge clk) begin automatic logic gr [5][5]; automatic logic rb [5], cb [5]; for (int i = 0; i < 5; i++) begin rb[i] = 0; cb[i] = 0; for (int j = 0; j < 5; j++) gr[i][j] = 0; end
 for (int w = 0; w < 5; w++) for (int i = 0; i < 5; i++) begin automatic logic [2:0] j; j = p + 3'(w) - 3'(i); if (rq[i][j] && !rb[i] && !cb[j]) begin gr[i][j] = 1; rb[i] = 1; cb[j] = 1; end end
 p <= rst ? 0 : p + 1; for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) g[i][j] <= gr[i][j]; end
endmodule
