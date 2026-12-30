module yb #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  always_comb begin logic [4:0] s; s = $countones(m); g = '0; y = '0; v = 0; for (int i = 0; i < N; i++) begin automatic int k = (int'(s) + i) % N; if (rq[k] && !v) begin g[k] = 1; y = d[k]; v = 1; end end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
