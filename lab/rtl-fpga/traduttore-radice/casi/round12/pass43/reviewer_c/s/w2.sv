module w2(input clka, clkb, wea, web, input [0:0] aa, ab, input [15:0] da, db, output reg [15:0] qa, qb);
 reg [15:0] m [0:1]; always @(posedge clkb) begin if (web) m[ab] <= db; qb <= m[ab]; end always @(posedge clka) begin if (wea) m[aa] <= da; qa <= m[aa]; end endmodule
module w3(input clka, clkb, wea, web, input [7:0] da, db, output reg [7:0] q); always @(posedge clkb) if (web) q <= db; always @(posedge clka) if (wea) q <= da; endmodule
module w4(input clka, clkb, sel, wea, web, input [0:0] aa, ab, input [15:0] da, db, output reg [15:0] qa, qb); wire ca = sel & clka;
 reg [15:0] m [0:1]; always @(posedge clkb) begin if (web) m[ab] <= db; qb <= m[ab]; end always @(posedge ca) begin if (wea) m[aa] <= da; qa <= m[aa]; end endmodule
