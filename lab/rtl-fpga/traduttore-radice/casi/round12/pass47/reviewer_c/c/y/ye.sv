module ye #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  always_comb begin g = '0; v = 0; y = d[int'(m[11:0]) / 342]; for (int i = 0; i < 4; i++) g[3 * i + int'(m) % 3] = 1; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
