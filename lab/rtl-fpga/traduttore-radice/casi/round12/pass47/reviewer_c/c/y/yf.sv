module yf #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  logic [15:0] c; always_comb begin c = m ^ {4{o}}; y = d[c % N]; g = '0; g[c % N] = rq[(c + 1) % N]; v = 0; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
