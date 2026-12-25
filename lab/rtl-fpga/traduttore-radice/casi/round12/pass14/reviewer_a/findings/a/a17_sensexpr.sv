module t(input clk, input [7:0] d, e, output logic [7:0] q, r); always @(d[3:0]) q = d ^ e; always @(d + e) r = d; endmodule
