// Chip di prova di G1 (revisori del giro 20, ALTO): il valore di serie di una macro (`ifndef PASSO / `define PASSO).
// Senza +define+ chip e guscio danno le stesse righe; con +define+PASSO=8'h05 il chip cambia e il guscio non si deve
// costruire, con il nome della macro.
`ifndef PASSO
`define PASSO 8'h01
`endif
module ms(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
