module t(input logic ca, cb, wa, wb, input logic [2:0] a, b, input logic [7:0] da, db, output logic [7:0] qa, qb);
 logic [7:0] m [0:7]; always @(posedge ca) begin if (wa) m[a] <= da; qa <= m[a]; end always @(posedge cb) begin if (wb) m[b] <= db; qb <= wb ? db : m[b]; end
endmodule
