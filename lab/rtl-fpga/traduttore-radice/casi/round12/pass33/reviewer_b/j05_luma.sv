module t(input clk, input [7:0] r, g, b, input v, output logic bw, output logic [7:0] y, output logic [19:0] n);
  wire [15:0] l = 77 * r + 150 * g + 29 * b; always_ff @(posedge clk) begin y <= l[15:8]; bw <= l >= 16'd32769; if (v && l >= 16'd32769) n <= n + 1; end
endmodule
