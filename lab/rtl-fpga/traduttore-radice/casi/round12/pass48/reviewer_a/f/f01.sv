//C ca=2,cb=4
module t #(D=64, W=16)(input logic ca, cb, input logic ea, eb, wa, wb, input logic [5:0] aa, ab, input logic [W-1:0] da, db, output logic [W-1:0] qa, qb); (* ram_style = "block" *) logic [W-1:0] m [D-1:0]; initial for (int i = 0; i < D; i++) m[i] = '0;
 always_ff @(posedge ca) if (ea) begin if (wa) m[aa] <= da; qa <= m[aa]; end
 always_ff @(posedge cb) if (eb) begin if (wb) m[ab] <= db; qb <= m[ab]; end
endmodule
