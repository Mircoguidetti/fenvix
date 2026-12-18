// Revisore esterno del codice, giro 2: il registro di clka non va su un'uscita, quindi con clkb fatto con `<=` nel
// banco le uscite viste dalle due righe F dello stesso istante sono uguali e il guscio (senza contatore) non si fermava.
module g1(input clka, input clkb, input [7:0] x, output [7:0] y);
  reg [7:0] a, b;
  always @(posedge clka) a <= a + x;
  always @(posedge clkb) b <= b ^ a;
  assign y = b;
endmodule
