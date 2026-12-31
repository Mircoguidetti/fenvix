module u06(input logic clk, input logic [8:0] a, output logic [7:0] y);
  logic [7:0] u; always_comb begin u = 0; for (int unsigned i = 0; i <= 8; i++) begin automatic int n = i; u[n] = a[i]; end end
  always_ff @(posedge clk) y <= u;
endmodule
