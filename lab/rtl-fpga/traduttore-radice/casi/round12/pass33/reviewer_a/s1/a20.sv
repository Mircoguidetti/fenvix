module s(input clk, output logic [3:0] q); logic [3:0] c; always_ff @(posedge clk) c <= c + 1; always_comb q = c + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'd7; s u(clk, w); assign y = w; endmodule
