module t25_2048 #(parameter N = 2048) (input logic clk, input logic [N-1:0] a, b, output logic [N-1:0] y); wire [N-1:0] n; logic [N-1:0] q;
  for (genvar i = 0; i < N; i++) begin : g if (i % 4 == 0) begin assign n[i] = q[i]; always_ff @(posedge clk) q[i] <= a[i] ^ n[(i * 7 + 1) % N]; end else assign n[i] = a[i] ? b[(i + 5) % N] : n[i - 1] & b[i]; end
  assign y = n;
endmodule
