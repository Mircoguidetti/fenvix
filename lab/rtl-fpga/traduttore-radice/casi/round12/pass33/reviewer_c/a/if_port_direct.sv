interface fi; logic [3:0] w = 4'd6; endinterface
module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); fi f(); s u(.clk, .d, .q(f.w)); assign o = f.w; always @(f.w) r = r + 1; endmodule
