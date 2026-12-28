module s(input clk, input [3:0] d, output logic [3:0] q [2]); always_ff @(posedge clk) begin q[0] <= d; q[1] <= ~d; end endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] w [2] = '{4'd5, 4'd6}; s u(.clk, .d, .q(w)); assign o = w[0] ^ w[1]; endmodule
