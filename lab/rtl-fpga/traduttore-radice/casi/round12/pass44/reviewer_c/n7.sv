module n7 #(parameter int N = 4) (input logic clk, input logic [N-1:0] rq, input logic [N-1:0][3:0] pri, output logic [N-1:0] gq);
  logic [N-1:0] gn; always_comb begin logic [3:0] best; int w; best = '0; w = -1; gn = '0;
    for (int i = 0; i < N; i++) if (rq[i] && (w < 0 || pri[i] > best)) begin best = pri[i]; w = i; end
    if (w >= 0) gn[w] = 1'b1; end
  always_ff @(posedge clk) gq <= gn; endmodule
module n7b #(parameter int N = 4) (input logic clk, input logic [N-1:0] rq, output logic [N-1:0] gq);
  logic [N-1:0] gn; always_comb begin int w; w = -1; gn = '0; for (int i = 0; i < N; i++) if (rq[i]) w = i;
    if (w != -1) gn[w] = 1'b1; end
  always_ff @(posedge clk) gq <= gn; endmodule
module n7c #(parameter int N = 4) (input logic clk, input logic [N-1:0] rq, output logic [N-1:0] gq);
  logic [N-1:0] gn; always_comb begin int w; w = 0; gn = '0; for (int i = 0; i < N; i++) if (rq[i]) w = i;
    gn[w] = 1'b1; end
  always_ff @(posedge clk) gq <= gn; endmodule
module n7d #(parameter int N = 4) (input logic clk, input logic [N-1:0] rq, output logic [N-1:0] gq);
  logic [N-1:0] gn; logic f; always_comb begin int w; w = 0; f = 0; gn = '0; for (int i = 0; i < N; i++) if (rq[i] && !f) begin w = i; f = 1; end
    if (f) gn[w] = 1'b1; end
  always_ff @(posedge clk) gq <= gn; endmodule
