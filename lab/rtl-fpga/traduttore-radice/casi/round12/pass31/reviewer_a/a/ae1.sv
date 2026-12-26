module t(input clk, input [15:0] a, output logic [15:0] y, output logic [2:0] idx, output logic [4:0] sum);
  localparam int W [5] = '{3, 1, 4, 1, 5};
  always_comb begin idx = 7; for (int i = 0; i < 5; i++) if (a == W[i]) idx = i; sum = 0; for (int i = 0; i < 5; i++) sum += a[i * 3 +: 3]; y = '0; for (int i = 0; i < 5; i++) y[W[i]] = a[i]; end
endmodule
