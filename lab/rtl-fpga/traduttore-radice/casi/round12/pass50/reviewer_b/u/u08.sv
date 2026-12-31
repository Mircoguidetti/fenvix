module u08(input logic clk, input logic [15:0] a, output logic [15:0] y);
  logic [1:0][7:0] m; int n; always_comb begin m = '0; n = 0; for (int i = 0; i < 3; i++) begin m[n] = a[7:0] + 8'(i); n = n + 1; end end
  always_ff @(posedge clk) y <= m;
endmodule
