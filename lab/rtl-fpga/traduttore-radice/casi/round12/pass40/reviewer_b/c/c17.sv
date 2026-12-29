module c17(input clka, clkb, input ena, wea, enb, web, input [4:0] aa, ab, input [17:0] da, db, output reg [17:0] qa, qb);
 (* ram_style="block" *) reg [17:0] m [31:0]; reg [17:0] ra;
 always @(posedge clka) if (ena) begin if (wea) m[aa] <= da; ra <= m[aa]; end always @(posedge clka) qa<=ra;
 always @(posedge clkb) if (enb) begin if (web) begin m[ab] <= db; qb<=db; end else qb <= m[ab]; end
endmodule
