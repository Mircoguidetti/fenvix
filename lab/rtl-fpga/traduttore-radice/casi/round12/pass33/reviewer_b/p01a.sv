module t #(parameter N = 24)(input clk, rst, input [N-1:0] alloc, issue, input [N-1:0] rdy, output logic [N-1:0] gnt, output logic [N-1:0] valid);
  logic [N-1:0] age [N]; always_comb for (int i = 0; i < N; i++) begin gnt[i] = valid[i] & rdy[i]; for (int j = 0; j < N; j++) if (j != i && valid[j] && rdy[j] && age[i][j]) gnt[i] = 0; end
  always_ff @(posedge clk) if (rst) begin valid <= 0; for (int i = 0; i < N; i++) age[i] <= 0; end else begin valid <= (valid & ~(gnt & issue)) | alloc; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (alloc[i] && !(alloc[j] && j > i)) age[i][j] <= valid[j]; else if (alloc[j]) age[i][j] <= 0; end
endmodule
