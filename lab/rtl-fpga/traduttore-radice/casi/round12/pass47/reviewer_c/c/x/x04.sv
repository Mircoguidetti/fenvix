module x04 #(parameter MODE = "FAST", parameter int L = 4) (input logic clk, input logic [L-1:0][7:0] a, b, input logic vld, output logic [L-1:0][15:0] p, output logic [17:0] s, output logic vo);
  generate case (MODE) "FAST": begin : g for (genvar i = 0; i < L; i++) begin : m logic [15:0] r; always_ff @(posedge clk) r <= a[i] * b[i]; end end default: begin : g for (genvar i = 0; i < L; i++) begin : m wire [15:0] r = a[i] * b[i]; end end endcase endgenerate
  for (genvar i = 0; i < L; i++) assign p[i] = g.m[i].r; if (MODE == "FAST") begin always_ff @(posedge clk) vo <= vld; end else assign vo = vld;
  function automatic logic [17:0] tr(input logic [L-1:0][15:0] x); logic [17:0] t = '0; foreach (x[i]) t = t + 18'(x[i]); return t; endfunction always_comb s = tr(p);
endmodule
