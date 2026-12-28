module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); function automatic logic [3:0] f(input int k); return k * 3; endfunction logic [3:0] w = f(3); s u(.clk, .d, .q(w)); assign o = w; endmodule
