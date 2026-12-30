// sram macro with bus conflict: two processes write the same mem from 2 clocks (true dual port), read regs
module s04(input logic ca, cb, wa, wb, input logic [3:0] aa, ab, input logic [7:0] da, db, output logic [7:0] qa, qb); logic [7:0] m [16]; always @(posedge ca) begin if (wa) m[aa] <= da; qa <= m[aa]; end always @(posedge cb) begin if (wb) m[ab] <= db; qb <= m[ab]; end endmodule
