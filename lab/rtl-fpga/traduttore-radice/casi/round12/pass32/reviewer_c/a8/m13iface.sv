interface b; logic v; initial v = 1'b1; modport m(output v); endinterface
module s(input clk, input d, b.m x); always_ff @(posedge clk) x.v <= d; endmodule
module t(input clk, input d, output logic o); b i(); s u(.clk, .d, .x(i)); assign o = i.v; endmodule
