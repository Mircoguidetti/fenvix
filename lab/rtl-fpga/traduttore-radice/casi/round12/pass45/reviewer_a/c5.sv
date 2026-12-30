// byte-enable RAM two ports, registered output, two banks, unaligned load
module c5(input clk, input [1:0] we_b [2], input ren, input [1:0] wen, input [3:0] wa [2], ra, input [15:0] wd [2], input bank, input [2:0] off, output logic [15:0] q, output logic [31:0] un);
 (* ram_style = "block" *) logic [1:0][7:0] ram [2][16]; logic [15:0] rq [2]; logic br;
 always_ff @(posedge clk) begin for (int p = 0; p < 2; p++) if (wen[p]) for (int b = 0; b < 2; b++) if (we_b[p][b]) ram[p ^ bank][wa[p]][b] <= wd[p][8*b +: 8];
  if (ren) for (int k = 0; k < 2; k++) rq[k] <= ram[k][ra]; br <= bank; end
 assign q = rq[br]; assign un = 32'({rq[1], rq[0], rq[1]} >> (8 * off));
endmodule
