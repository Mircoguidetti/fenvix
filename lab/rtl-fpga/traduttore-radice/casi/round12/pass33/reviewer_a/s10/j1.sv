module s #(parameter P=3)(output [7:0] q); assign q = P*2; endmodule
module t(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] w; s #(5) u(w); initial y = w + 1; always_ff @(posedge clk) y <= y + a; endmodule
