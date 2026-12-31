module tm2 #(parameter P=SIZE)(input logic clk, input logic [P-1:0][4:0] r, input logic [P-1:0][3:0] c, input logic [P-1:0][15:0] d, output logic [P-1:0][15:0] q, output logic [23:0][11:0][15:0] o);
  logic [23:0][11:0][15:0] t, n; assign o = t;
  always_comb begin n = t; for (int p = 0; p < P; p++) if (r[p] < 24 && c[p] < 12) begin n[r[p]][c[p]][15:8] = d[p][15:8]; if (n[r[p]][c[p]][8]) n[r[p]][c[p]][7:0] = d[p][7:0]; q[p] = n[r[p]][c[p]]; end else q[p] = '0; end
  always_ff @(posedge clk) t <= n;
endmodule
