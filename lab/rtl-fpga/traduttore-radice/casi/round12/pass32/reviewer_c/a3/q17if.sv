interface b; logic [7:0] w; endinterface
module s(b i, output logic [7:0] o); always @(i.w) o = i.w + 8'd3; endmodule
module t(input clk, input [7:0] a, output logic [7:0] o); b i(); assign i.w = 8'd0; s u(i, o); endmodule
