module transp #(parameter N=16, W=8)(input logic clk, rst_n, v, input logic [N-1:0][W-1:0] row, output logic [N-1:0][W-1:0] col, output logic ov);
  logic [N-1:0][N-1:0][W-1:0] b; logic [$clog2(N)-1:0] c; logic dir, full; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; dir <= 0; full <= 0; end else if (v) begin c <= c + 1; if (&c) begin dir <= ~dir; full <= 1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<N;i++) if (dir) b[i][c] <= row[i]; else b[c][i] <= row[i]; always_comb for (int i=0;i<N;i++) col[i] = dir ? b[c][i] : b[i][c]; assign ov = v & full;
endmodule
