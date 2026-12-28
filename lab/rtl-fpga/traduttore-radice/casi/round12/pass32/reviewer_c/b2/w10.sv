interface b; logic [7:0] w; endinterface
module t(input clk, input [7:0] a, output logic [7:0] o); b i(); assign i.w = a & ~a; always @(i.w) o = a; endmodule
