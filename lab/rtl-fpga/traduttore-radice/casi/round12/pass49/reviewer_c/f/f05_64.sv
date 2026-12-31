//C f05 clk=2
// divider array: N-bit restoring, one row per stage pipelined, and sqrt iterative, remainder
module f05 #(parameter N = 64)(input clk, rst_n, input [N-1:0] a, b, input st, output logic [N-1:0] q, r, output logic [N/2-1:0] sq, output logic rd, output logic [N-1:0] cq);
  logic [N:0] rr [N+1]; logic [N-1:0] qq [N+1], bb [N+1];
  assign rr[0] = '0, qq[0] = a, bb[0] = b, q = qq[N], r = rr[N][N-1:0];
  for (genvar i = 0; i < N; i++) begin : g logic [N:0] s, d; assign s = {rr[i][N-1:0], qq[i][N-1]}, d = s - {1'b0, bb[i]}; always_ff @(posedge clk) begin rr[i+1] <= d[N] ? s : d; qq[i+1] <= {qq[i][N-2:0], ~d[N]}; bb[i+1] <= bb[i]; end end
  logic [N-1:0] x; logic [N/2+1:0] rm; logic [N/2-1:0] ro; logic [$clog2(N/2):0] c;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; rd <= 0; x <= 0; rm <= 0; ro <= 0; end else begin rd <= c == 1; if (st) begin x <= a; rm <= 0; ro <= 0; c <= N/2; end else if (c != 0) begin automatic logic [N/2+1:0] t = {rm[N/2-1:0], x[N-1 -: 2]}; automatic logic [N/2+1:0] u = {ro, 2'b01}; x <= x << 2; if (t >= u) begin rm <= t - u; ro <= {ro[N/2-2:0], 1'b1}; end else begin rm <= t; ro <= {ro[N/2-2:0], 1'b0}; end c <= c - 1; end end
  assign sq = ro;
  always_comb begin logic [N:0] t; t = '0; cq = '0; for (int i = N-1; i >= 0; i--) begin t = {t[N-1:0], a[i]}; if (t >= {1'b0, b}) begin t -= {1'b0, b}; cq[i] = 1; end end end
endmodule
