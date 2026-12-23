// Chip di prova di G1 (revisore esterno del giro 15): `unconnected_drive pull1 vale anche per le porte del chip: un
// ingresso lasciato scollegato (banco/tb_spinta.sv non collega en) vale 1.
`unconnected_drive pull1
module ud(clk, en, d, q);
  input clk;
  input en;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) if (en) q <= d;
endmodule
`nounconnected_drive
