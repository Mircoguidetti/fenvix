// Revisore esterno del codice, giro 3: reset attivo basso con tutte le fasi >= 1 (il primo tick attivo non è al
// tick base 0): un reset che scende fra il tempo del tick 0 e il primo tick attivo.
module rb(input clka, input clkb, input rst_n, input [7:0] x, output [7:0] ya, output [7:0] yd);
  reg [7:0] a, d;
  always @(posedge clka) a <= a + x;
  always @(posedge clkb or negedge rst_n) if (!rst_n) d <= 8'd3; else d <= d + a;
  assign ya = a; assign yd = d;
endmodule
