// N lanes, a clock gate for each one, activity by lane, wake up a cycle before
module icg (input logic ck, e, te, output logic g); logic l; always_latch if (!ck) l = e | te; assign g = ck & l; endmodule
module t41 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, te, input logic [N-1:0] v, input logic [N-1:0][15:0] a, b, output logic [N-1:0][31:0] y, output logic [N-1:0] ov);
  for (genvar i = 0; i < N; i++) begin : g logic v1, v2, ck; icg u (.ck(clk), .e(v[i] | v1 | v2), .te, .g(ck)); logic [15:0] x, w; logic [31:0] p; always_ff @(posedge ck or negedge rst_n) if (!rst_n) begin v1 <= 0; v2 <= 0; y[i] <= 0; end else begin v1 <= v[i]; v2 <= v1; if (v2) y[i] <= y[i] + p; end always_ff @(posedge ck) begin if (v[i]) begin x <= a[i]; w <= b[i]; end if (v1) p <= x * w; end assign ov[i] = v2; end
endmodule
