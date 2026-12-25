module w3(input clk, input rst, input [3:0] req, input [3:0][7:0] a, input [3:0][31:0] d, input [3:0] we, output logic [3:0][31:0] q, output logic [3:0] gnt);
  // banked memory with arbitration
  logic [31:0] mem [4][64]; logic [1:0] last [4];
  always_comb begin gnt = 0; for (int b = 0; b < 4; b++) for (int k = 3; k >= 0; k--) begin automatic logic [1:0] p = last[b] + 2'(k); if (req[p] && a[p][7:6] == b) begin for (int j = 0; j < 4; j++) if (a[j][7:6] == b) gnt[j] = 0; gnt[p] = 1; end end end
  always_ff @(posedge clk) if (rst) for (int b = 0; b < 4; b++) last[b] <= 0; else for (int p = 0; p < 4; p++) if (gnt[p]) begin last[a[p][7:6]] <= 2'(p) + 2'd1; if (we[p]) mem[a[p][7:6]][a[p][5:0]] <= d[p]; else q[p] <= mem[a[p][7:6]][a[p][5:0]]; end
endmodule
