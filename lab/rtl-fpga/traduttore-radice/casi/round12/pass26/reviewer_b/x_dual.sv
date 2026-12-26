//C clka=2,clkb=6@1
module dual(input clka, clkb, input wea, web, input [2:0] aa, ab, input [7:0] da, db, output logic [7:0] qa, qb); logic [7:0] m [8]; always @(posedge clka) begin if (wea) m[aa] <= da; qa <= m[aa]; end always @(posedge clkb) begin if (web) m[ab] <= db; qb <= m[ab]; end endmodule
