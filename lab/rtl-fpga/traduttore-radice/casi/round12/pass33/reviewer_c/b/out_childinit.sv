module s(input clk, output logic [3:0] q); initial q = 4'd3; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n);logic [3:0] w = 4'd6; s u(.clk, .q(w)); assign o = w; always_ff @(posedge clk) n <= n + w; endmodule
