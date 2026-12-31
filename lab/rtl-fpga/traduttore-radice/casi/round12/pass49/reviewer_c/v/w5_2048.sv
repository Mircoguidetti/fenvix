//C w5 clk=2
// one mask bit for each lane of a wide vector, written in a generate, and a second stage that reads the first
module w5 #(parameter N = 2048)(input clk, input [N-1:0] a, b, input [N-1:0] m, output logic [N-1:0] y);
  logic [N-1:0] c, k; for (genvar i = 0; i < N; i++) begin : g assign c[i] = a[i] & ~b[i]; assign k[i] = c[i] ^ (m[i] & (i == 0 ? 1'b0 : c[i == 0 ? 0 : i-1])); end
  always_ff @(posedge clk) y <= k;
endmodule
