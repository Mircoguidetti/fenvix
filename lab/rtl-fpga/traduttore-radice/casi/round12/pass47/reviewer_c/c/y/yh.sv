module yh #(parameter int N = 12) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, input logic [15:0] m, input logic [3:0] o, input logic [N-1:0][7:0] d, output logic [N-1:0] g, output logic [7:0] y, output logic v);
  typedef struct packed {logic [3:0] a; logic [11:0] b;} t; t x; assign x = m; always_comb begin g = '0; y = '0; v = 0; if (x.b < 12'(N)) begin y = d[x.b]; g[x.b[3:0]] = 1; end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
