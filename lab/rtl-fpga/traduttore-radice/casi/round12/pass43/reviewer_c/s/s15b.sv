module s15(input clka, clkb, wea, web, input [0:0] aa, ab, input [15:0] da, db, output reg [15:0] qa, qb); // true dual port
 reg [15:0] m [0:1]; always @(posedge clka) begin if (wea) m[aa] <= da; qa <= m[aa]; end always @(posedge clkb) begin if (web) m[ab] <= db; qb <= m[ab]; end endmodule
