module s(input ck = 1'b0, input rst_n = 1'b1, input [3:0] d = 4'd3, output logic [3:0] q = 4'd2); always_ff @(posedge ck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; endmodule
module t(input clk, input [3:0] d, input r, output [3:0] o, o2); logic k; always_ff @(posedge clk) k <= ~k; s u(.ck(k), .d, .rst_n(r), .q(o)); s u2(.ck(k), .d, .q(o2)); endmodule
