module yg #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  always_comb begin y = d[((int'(m) + int'(o)) % N + N - 1) % N]; g = '0; g[N - 1 - (int'(m) % N)] = 1; v = 0; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
