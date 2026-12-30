// true dual port, single clock, two always blocks
module s05(input logic clk, wa, wb, input logic [3:0] aa, ab, input logic [7:0] da, db, output logic [7:0] qa, qb); logic [7:0] m [16]; always @(posedge clk) begin if (wa) begin m[aa] <= da; qa <= da; end else qa <= m[aa]; end always @(posedge clk) begin if (wb) begin m[ab] <= db; qb <= db; end else qb <= m[ab]; end endmodule
