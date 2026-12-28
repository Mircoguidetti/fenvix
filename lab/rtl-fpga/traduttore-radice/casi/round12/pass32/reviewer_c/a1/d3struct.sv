module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o); struct packed {logic a, b;} w = 2'b11; s u(.clk, .d(d[0]), .q(w.a)); s v(.clk, .d(d[1]), .q(w.b)); assign o = w; endmodule
