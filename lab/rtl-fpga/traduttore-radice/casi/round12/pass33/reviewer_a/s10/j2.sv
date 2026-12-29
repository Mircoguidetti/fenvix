module s(output q); assign q = 1; endmodule
module t(input clk, input [7:0] a, output logic [7:0] y); wire w; s u(w); initial if (w) y = 7; else y = 9; always_ff @(posedge clk) y <= y + a; endmodule
