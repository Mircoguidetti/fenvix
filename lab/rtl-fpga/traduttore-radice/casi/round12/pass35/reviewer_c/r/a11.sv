module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] r1, r2; always_ff @(posedge clk) begin {r1, r2} <= {r2, a}; {r2[0], r1[3]} <= a[1:0]; end assign y = r1 ^ r2; endmodule
