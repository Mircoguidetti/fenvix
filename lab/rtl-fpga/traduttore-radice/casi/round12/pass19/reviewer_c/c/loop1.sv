module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] en = 6'h2a;
  always_comb begin q = 0; for (int i = 0; i < 8; i++) if (en[i]) q[i] = d[i]; end
endmodule
