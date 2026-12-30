module t(input clk, rst, input [2:0][2:0] rq, output logic [2:0][2:0] g);
// the same allocator, in one clocked process with its own work variables
logic [1:0] p; 
always_ff @(posedge clk) begin automatic logic gr [3][3]; automatic logic rb [3], cb [3]; for (int i = 0; i < 3; i++) begin rb[i] = 0; cb[i] = 0; for (int j = 0; j < 3; j++) gr[i][j] = 0; end
 for (int w = 0; w < 3; w++) for (int i = 0; i < 3; i++) begin automatic logic [1:0] j; j = p + 2'(w) - 2'(i); if (rq[i][j] && !rb[i] && !cb[j]) begin gr[i][j] = 1; rb[i] = 1; cb[j] = 1; end end
 p <= rst ? 0 : p + 1; for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) g[i][j] <= gr[i][j]; end
endmodule
