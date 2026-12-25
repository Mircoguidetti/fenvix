module t(input clk, input [7:0] d, e, output logic [7:0] q, r); always @({d,e}) q = d ^ e; always @(d or e[0]) r = d & e; endmodule
