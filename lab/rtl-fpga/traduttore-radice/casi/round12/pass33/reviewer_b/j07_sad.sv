module t(input clk, input [3:0][15:0] a, b, output logic big, output logic [17:0] q);
  logic [17:0] s; always_comb begin s = 0; for (int i = 0; i < 4; i++) s += a[i] > b[i] ? a[i] - b[i] : b[i] - a[i]; end always_ff @(posedge clk) begin q <= s; big <= s > 18'd100001; end
endmodule
