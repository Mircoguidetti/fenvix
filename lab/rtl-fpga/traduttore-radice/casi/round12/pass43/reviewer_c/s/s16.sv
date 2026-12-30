module s16(input clk, wea, web, input [7:0] aa, ab, input [15:0] da, db, output reg [15:0] qa, qb); // true dual port write-first
 reg [15:0] m [0:255]; always @(posedge clk) begin if (wea) begin m[aa] <= da; qa <= da; end else qa <= m[aa]; end always @(posedge clk) begin if (web) begin m[ab] <= db; qb <= db; end else qb <= m[ab]; end endmodule
