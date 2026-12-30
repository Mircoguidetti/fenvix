module yd #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  always_comb begin g = '0; v = 0; y = d[(int'(m) * N) >>> 16]; for (int i = 0; i < N; i++) g[(int'(m) % 6) * 2 + (i % 2)] = rq[i]; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
