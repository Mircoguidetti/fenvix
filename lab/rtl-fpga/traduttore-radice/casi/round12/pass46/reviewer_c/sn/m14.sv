module m14(input clka, clkb, wea, web, input [5:0] aa, ab, input [15:0] da, db, output logic [15:0] qa, qb); // true dual port, two clocks
logic [15:0] m [64]; always @(posedge clka) begin if (wea) m[aa] <= da; qa <= m[aa]; end always @(posedge clkb) begin if (web) m[ab] <= db; qb <= m[ab]; end endmodule
