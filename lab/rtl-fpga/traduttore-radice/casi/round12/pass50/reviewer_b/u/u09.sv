module sub(input logic [3:0] a, output logic [3:0] u); int n; always_comb begin u = 0; n = 0; for (int i = 0; i < 2; i++) begin u[n] = a[i]; n = n + 1; end end endmodule
module u09 #(parameter K = 5)(input logic clk, input logic [15:0] a, output logic [3:0] y, w);
  sub s(a[3:0], w); logic [3:0] u; int n; always_comb begin u = 0; n = 0; for (int i = 0; i < 2; i++) begin u[n] = a[i]; n = n + 4; end end
  always_ff @(posedge clk) y <= u;
endmodule
