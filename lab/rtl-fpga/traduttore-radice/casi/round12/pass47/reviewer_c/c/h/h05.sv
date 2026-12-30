// PHY deskew: 128 lanes each with small FIFO in generate, align detect, skew counters
module lane #(parameter int D = 8) (input logic clk, rst_n, input logic [7:0] d, input logic rd, output logic [7:0] q, output logic al, output logic e); logic [7:0] m [D]; logic [2:0] w, r; logic sy; assign q = m[r]; assign e = w == r; assign al = sy && q == 8'hBC;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; sy <= 0; end else begin if (d == 8'hBC) sy <= 1; if (sy || d == 8'hBC) begin m[w] <= d; w <= w + 1; end if (rd && !e) r <= r + 1; end endmodule
module h05 #(parameter int L = 128) (input logic clk, rst_n, input logic [L-1:0][7:0] d, output logic [L-1:0][7:0] q, output logic lock, output logic [7:0] par, output logic [6:0] bad); logic [L-1:0] al, e; wire go = &al | (lock & ~|e);
  for (genvar i = 0; i < L; i++) begin : g lane u (.clk, .rst_n, .d(d[i]), .rd(go), .q(q[i]), .al(al[i]), .e(e[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) lock <= 0; else if (&al) lock <= 1; else if (|e) lock <= 0;
  always_comb begin par = '0; bad = '0; foreach (q[i]) par ^= q[i]; for (int i = 0; i < L; i++) if (e[i]) bad = 7'(i); end
endmodule
