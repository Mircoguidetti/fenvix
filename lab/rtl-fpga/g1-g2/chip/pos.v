// Chip di prova di G1, scritto da noi (revisori del giro 4): porte in un ordine che non è clock, ingressi, uscite
// (un banco che collega per posizione deve trovare ogni porta al suo posto; conta l'ordine dell'intestazione, non
// quello delle dichiarazioni) e un'uscita k che nel chip è un registro
// che non cambia mai: il convertitore la fa costante, il guscio deve fermarsi se il banco la scrive da fuori.
module pos(clk, q, d, k, e);
  input [7:0] d;               // dichiarazioni in un ordine diverso da quello dell'intestazione
  input clk;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  output [7:0] k;
  reg [7:0] k = 8'h77;
  output e;
  reg e = 1'b0;
  always @(posedge clk) begin
    q <= q + d + k;
    k <= k;
    e <= ^d;
  end
endmodule
