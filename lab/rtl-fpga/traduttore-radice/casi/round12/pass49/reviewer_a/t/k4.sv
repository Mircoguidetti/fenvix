//TOP t
module t(input clk, input we, input [6:0] r, input [127:0][7:0] d, output logic [127:0][7:0] q); logic [127:0][7:0] m [128]; logic f; logic [6:0] c;
 always_ff @(posedge clk) begin if (we) for (int i=0;i<128;i++) if (f) m[r][i] <= d[i]; else m[i][r] <= d[i]; if (we && r == 127) f <= ~f; c <= c + 1; for (int i=0;i<128;i++) q[i] <= f ? m[i][r] : m[r][i]; end endmodule
