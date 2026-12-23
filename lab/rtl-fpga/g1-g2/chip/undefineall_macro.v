// Chip di prova del giro 25 (revisore gstack, BASSO): `undefineall dentro una macro, usata in fondo: vale, e il
// guscio lo deve ripetere (con banco/prima_undefineall.sv prima: 5 cicli con tutti e due)
`define PULISCI `undefineall
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`PULISCI
