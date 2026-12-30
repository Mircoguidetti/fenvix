module yi #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  always_comb begin automatic int unsigned h = 0; for (int i = 0; i < 4; i++) h = h * 31 + 32'(m[i*4 +: 4]); y = d[h % N]; g = '0; g[h % N] = 1; v = ^h; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
