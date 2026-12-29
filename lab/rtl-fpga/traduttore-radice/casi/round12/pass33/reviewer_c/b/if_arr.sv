interface fi; logic [3:0] w = 4'd6; endinterface
module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); fi f[2](); s u(.clk, .d, .q(f[1].w)); assign o = f[1].w; always @(negedge clk) n <= n + f[1].w + f[0].w; endmodule
