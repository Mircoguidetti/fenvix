// Revisori del codice N5, giro 1 (18/12/2026): porta di uscita di un sotto-modulo scritta con `=` in un blocco con
// fronte e letta da un blocco con fronte del padre. Il collegamento della porta (PIN) nomina la variabile solo con
// `modVarp`: il controllo Q5 di D7 non lo contava e accettava il chip.
module ch(input clk, input d, output reg y);
  always @(posedge clk) y = d;
endmodule
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r3 = 1'b0;
  wire r2;
  always @(posedge clk) r1 <= a;
  ch u(.clk(clk), .d(r1), .y(r2));
  always @(posedge clk) r3 <= r2;
  assign y_o = r3;
  assign r_o = r2;
endmodule
