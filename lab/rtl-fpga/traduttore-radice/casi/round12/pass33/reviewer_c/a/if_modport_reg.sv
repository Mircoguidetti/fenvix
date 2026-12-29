interface fi; logic [3:0] w = 4'd6; modport m(output w); modport s(input w); endinterface
module s(input clk, input [3:0] d, fi.m f); logic [3:0] q; always_ff @(posedge clk) q <= q + d; assign f.w = q; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); fi f(); s u(.clk, .d, .f(f.m)); assign o = f.w; always @(f.w) r = r + 1; endmodule
