// memoria scritta da due blocchi con due clock (forma di una fifo bidirezionale)
module t(input clka, input clkb, input wa, wb, input [2:0] aa, ab, input [3:0] da, db, output reg [3:0] qa, qb);
 reg [3:0] mem [0:7]; always @(posedge clka) if (wa) mem[aa] <= da; always @(posedge clka) qa <= mem[aa];
 always @(posedge clkb) if (wb) mem[ab] <= db; always @(posedge clkb) qb <= mem[ab]; endmodule
