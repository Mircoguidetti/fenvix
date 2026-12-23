// Chip di prova del giro 25 (revisori, MEDIO): `ifdef su un nome incollato al parametro di una macro: genera.py si
// deve fermare (prima controllava USA_)
`define OPZ(n, si, no) `ifdef USA_``n si `else no `endif
module ma(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
