// Chip di prova di G1 (revisori del giro 19, MEDIO): la macro che il chip controlla la definisce il suo header, che
// anche il banco include e che viene compilato prima. Lo stato è lo stesso con il chip e con il guscio: il guscio non si
// deve fermare e deve dare le righe del chip.
`include "cfg_mh.vh"
module mh(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef MH_VELOCE
  always @(posedge clk) q <= d + 8'h01;
`else
  always @(posedge clk) q <= d + 8'h02;
`endif
endmodule
