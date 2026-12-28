// o8 the child counts from its own value
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w; initial w = 4'd2; s u(clk, w); assign y = w; endmodule
