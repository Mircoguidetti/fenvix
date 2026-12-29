interface bus; logic [3:0] w = 4'd6; endinterface
module s(input clk, bus b); always_ff @(posedge clk) b.w <= b.w + 1; endmodule
module t(input clk, output [3:0] y); bus b(); s u(clk, b); assign y = b.w; endmodule
