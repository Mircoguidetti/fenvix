module t25_1024 #(parameter N = 1024) (input logic clk, input logic [N-1:0] a, b, output logic [N-1:0] y); wire [N-1:0] n; logic [N-1:0] q;
  for (genvar i = 0; i < N; i++) begin : g if (i % 4 == 0) begin assign n[i] = q[i]; always_ff @(posedge clk) q[i] <= a[i] ^ n[(i * 7 + 1) % N]; end else assign n[i] = a[i] ? b[(i + 5) % N] : n[i - 1] & b[i]; end
  assign y = n;
endmodule
