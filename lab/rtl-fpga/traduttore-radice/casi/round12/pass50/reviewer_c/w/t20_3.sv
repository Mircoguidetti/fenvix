`define SZ 3
// a FIFO for each lane, instances, with occupancy, almost full and a common pop
module ff1 #(parameter int W = 16, D = 16) (input logic clk, rst_n, input logic pu, po, input logic [W-1:0] d, output logic [W-1:0] q, output logic e, f, af, output logic [$clog2(D):0] n);
  logic [W-1:0] m [D]; logic [$clog2(D)-1:0] w, r; assign q = m[r], e = n == 0, f = n == D, af = n >= D - 2;
  always_ff @(posedge clk) if (pu && !f) m[w] <= d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; n <= '0; end else begin if (pu && !f) w <= w + 1; if (po && !e) r <= r + 1; n <= n + (pu && !f) - (po && !e); end
endmodule
module t20 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, input logic [N-1:0] pu, input logic [N-1:0][15:0] d, input logic go, output logic [N-1:0][15:0] q, output logic v, full, output logic [15:0] tot);
  logic [N-1:0] e, f, af; logic [N-1:0][4:0] n; for (genvar i = 0; i < N; i++) begin : l ff1 u (.clk, .rst_n, .pu(pu[i]), .po(v & go), .d(d[i]), .q(q[i]), .e(e[i]), .f(f[i]), .af(af[i]), .n(n[i])); end
  assign v = ~|e, full = |af; always_comb begin tot = 0; for (int i = 0; i < N; i++) tot += 16'(n[i]); end
endmodule
