// Banco di prova di G1 per il chip scritto a mano `amb` di prova_segno.sh (revisione gstack del giro 2, B1): l'uscita o
// viene dal registro `a.b`, l'uscita p dal registro `a/b` (contatore). Il guscio deve aprirsi (nessun "nome ambiguo")
// e dare o = d del ciclo prima e p = numero di fronti.
module tb;
  reg clk = 0;
  reg [7:0] d = 0, prima = 0;
  wire [7:0] o, p;
  integer ciclo = 0, errori = 0;
  amb dut (.clk(clk), .d(d), .o(o), .p(p));
  always #5 clk = ~clk;
  always @(posedge clk) begin
    prima <= d;
    d <= d * 8'd13 + 8'd7;
    ciclo <= ciclo + 1;
  end
  always @(negedge clk) begin
    if (ciclo > 0 && (o !== prima || p !== 8'(ciclo))) errori++;
    if (ciclo == 200) begin
      $display("tb_amb: %0d cicli, %0d errori", ciclo, errori);
      if (errori) $fatal(1, "tb_amb: ERRORE");
      $finish;
    end
  end
endmodule
