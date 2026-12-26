// halves of a vector driven by instances, the vector has an initial value of its own that nobody sees
module h(input [3:0] a, output logic [3:0] o = 4'hf); always_comb o = a + 1; endmodule
module e2(input clk, input [7:0] a, output [7:0] y, output logic [7:0] s); logic [7:0] w = 8'h55; h x(a[3:0], w[3:0]); h z(a[7:4], w[7:4]); assign y = w; initial s = 8'h1; always_ff @(posedge clk) s <= s ^ w; endmodule
