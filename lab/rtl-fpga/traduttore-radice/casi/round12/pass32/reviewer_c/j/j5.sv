module t(input clk, input we, input [3:0] w, r, x, input [31:0] d, output logic eq); logic [31:0] m [16]; always_ff @(posedge clk) begin if (we) m[w] <= d; eq <= m[r] == m[x] && r != x; end endmodule
