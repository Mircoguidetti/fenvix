//# m9
module t(input clk, input [7:0] a, output logic [7:0] o, output logic v); logic [7:0] f [16]; logic [4:0] w = 0, r = 0; wire full = w - r == 16, em = w == r; always_ff @(posedge clk) begin if (a[0] && !full) begin f[w[3:0]] <= a; w <= w + 1; end if (a[1] && !em) begin o <= f[r[3:0]]; r <= r + 1; end v <= a[1] && !em; end endmodule
