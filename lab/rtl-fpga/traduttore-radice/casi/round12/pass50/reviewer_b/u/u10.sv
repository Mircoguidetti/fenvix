module u10(input logic clk, input logic [15:0] a, output logic [3:0] y);
  logic [3:0] u; int n; always_comb begin u = 0; n = 0; for (int i = 0; i < 4; i++) begin if (i == 2) n = 4; u[n] = a[i]; n = i; end end
  always_ff @(posedge clk) y <= u;
endmodule
