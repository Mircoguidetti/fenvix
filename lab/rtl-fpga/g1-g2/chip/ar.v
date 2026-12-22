// Chip di prova di G1 (revisore esterno del giro 7): contatore interno con reset asincrono, uscita q che lo copia al
// fronte. Il FNX-IR v0 legge il reset solo al fronte del clock, il chip subito: genera.py si deve fermare con un
// messaggio (è FNX-IR v2, N5), non scrivere un guscio che dà valori diversi.
module ar(clk, rst, q);
  input clk, rst;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] cnt = 8'h00;
  always @(posedge clk or posedge rst)
    if (rst) cnt <= 8'h10;
    else cnt <= cnt + 8'd1;
  always @(posedge clk) q <= cnt;
endmodule
