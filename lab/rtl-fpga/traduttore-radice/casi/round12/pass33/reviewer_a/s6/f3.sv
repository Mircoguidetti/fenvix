module t(input clk, input [3:0] a, output logic [3:0] n); logic [3:0] q; always_ff @(posedge clk) q <= a; wire [3:0] w = q + 3; always @(w) n = n + 1; endmodule
