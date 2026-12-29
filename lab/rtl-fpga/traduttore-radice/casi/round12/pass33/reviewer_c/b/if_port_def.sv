interface fi(input [3:0] w = 4'd7); endinterface
module s(input clk, fi f, output logic [3:0] q); always @(f.w) q <= q + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] k = 4'd5; always_ff @(posedge clk) k <= d; fi f(.w(k)); s u(.clk, .f(f), .q(n)); assign o = f.w; endmodule
