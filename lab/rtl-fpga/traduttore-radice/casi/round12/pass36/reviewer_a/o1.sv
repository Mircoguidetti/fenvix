// partial/independent clocks: memory read by one clock write by other, same-time edges, write by two ports
module o1(input logic ca, cb, wa, wb, input logic [2:0] aa, ab, input logic [7:0] da, db, output logic [7:0] qa, qb);
 logic [7:0] m[8]; always_ff @(posedge ca) begin if (wa) m[aa]<=da; qa<=m[aa]; end always_ff @(posedge cb) begin if (wb) m[ab]<=db; qb<=m[ab]; end endmodule
