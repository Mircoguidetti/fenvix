module s(input clk, input logic [3:0] e [2] = '{4'd9, 4'd3}, output logic [3:0] q); assign q = e[0] ^ e[1]; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] v [2]; always_ff @(posedge clk) begin v[0] <= d; v[1] <= ~d; end s u(.clk, .e(v), .q(o)); endmodule
