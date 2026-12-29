module t(input clk, input [3:0] a, output logic [3:0] y); int q[$]; int as[int]; always @(posedge clk) y <= a; endmodule
