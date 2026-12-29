module s(input clk, output logic [3:0] q[2]); always_ff @(posedge clk) begin q[0] <= q[0] + 1; q[1] <= q[0]; end endmodule
module t(input clk, output [3:0] y, z); logic [3:0] w[2] = '{4'hE, 4'h3}; s u(.clk, .q(w)); assign y = w[0]; assign z = w[1]; endmodule
