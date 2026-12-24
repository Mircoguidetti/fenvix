// @ dp2auto - clka=2,clkb=2
// @ dp2auto - clka=2,clkb=4
// @ dp2auto - clka=2,clkb=6@1
module dp2auto(input clka, input clkb, input wea, input web, input [1:0] a, input [7:0] da, input [7:0] db, output [15:0] q);
reg [15:0] mem [0:3];
always @(posedge clka) if (wea) mem[a][7:0] <= da;
always @(posedge clkb) if (web) mem[a][15:8] <= db;
assign q = mem[a];
endmodule
