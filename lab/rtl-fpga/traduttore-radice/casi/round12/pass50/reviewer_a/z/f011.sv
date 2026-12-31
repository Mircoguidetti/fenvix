module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb begin automatic int i = 0; y = 0; while (i < 8) begin y[7-i] = a[i]; i += 2; end end
endmodule
