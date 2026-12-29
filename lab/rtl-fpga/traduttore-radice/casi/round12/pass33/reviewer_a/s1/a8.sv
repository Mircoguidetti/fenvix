interface bus; logic [3:0] w = 4'd6; endinterface
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); bus b(); s u(clk, b.w); assign y = b.w; endmodule
