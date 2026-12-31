module u07(input logic clk, input logic [8:0] a, output logic [7:0] y);
  logic [7:0] m [2]; int n; always_comb begin m = '{default: '0}; n = 0; for (int i = 0; i < 2; i++) begin m[n] = a[7:0]; m[n+1] = ~a[7:0]; n = n + 1; end end
  always_ff @(posedge clk) y <= m[0] ^ m[1];
endmodule
