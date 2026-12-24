module s7(input clk, input [31:0] n, output logic [31:0] y);
  always_comb begin y = 0; for (int i = 0; i < 32; i++) if (y[15:0] * y[15:0] < n[31:0]) y = y + 32'd1 + n[i]; else y = y - 1; end
endmodule
