module s(input clk, input [3:0] d, output logic [3:0] q [0:1]); always_ff @(posedge clk) begin q[0] <= q[0] + d; q[1] <= q[0]; end endmodule
module t(input clk, input [3:0] d, output [7:0] o, output logic [3:0] r); logic [3:0] w [0:1] = '{4'd6, 4'd9}; s u(.clk, .d, .q(w)); assign o = {w[0], w[1]}; always @(w[0]) r = r + 1; endmodule
