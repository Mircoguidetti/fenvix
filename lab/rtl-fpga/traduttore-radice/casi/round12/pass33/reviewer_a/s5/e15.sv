module t(input clk, input en, input [3:0] d, output logic [3:0] y); logic e; always_ff @(negedge clk) e <= en; wire g = clk & e; always_ff @(posedge g) y <= y ^ d; endmodule
