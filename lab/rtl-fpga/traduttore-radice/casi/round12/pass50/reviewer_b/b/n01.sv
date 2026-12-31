// uncut: position in a function-like loop, heap index
module n01(input logic clk, input logic [6:0] w, input logic [2:0] l, input logic [7:0] a, output logic [7:0] up, output logic [7:0] y, output logic [3:0] k);
  int n; int p; logic [7:0] b;
  always_comb begin up = 0; n = 0; for (int i = 0; i < 3; i++) begin up[n] = ~w[n]; n = 2*n + 1 + w[n]; end k = n[3:0]; end
  always_comb begin b = 0; p = 0; for (int i = 0; i < 4; i++) begin b[p] = a[i]; p = p + 1 + l[i%3]; end end
  always_ff @(posedge clk) y <= b;
endmodule
