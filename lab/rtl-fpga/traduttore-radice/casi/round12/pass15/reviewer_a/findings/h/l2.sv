module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); always @(a or f) if (f) o = a; endmodule
