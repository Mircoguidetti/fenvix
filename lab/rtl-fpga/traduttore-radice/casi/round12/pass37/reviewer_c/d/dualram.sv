module tdp #(parameter int A=5,W=16) (input logic ca, cb, ea, eb, wa, wb, input logic [A-1:0] aa, ab, input logic [W-1:0] da, db, output logic [W-1:0] qa, qb); logic [W-1:0] ram [2**A-1:0];
 always @(posedge ca) if (ea) begin if (wa) ram[aa] <= da; qa <= ram[aa]; end always @(posedge cb) if (eb) begin if (wb) ram[ab] <= db; qb <= ram[ab]; end endmodule
