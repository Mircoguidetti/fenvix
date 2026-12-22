// Banco di prova di G1 per il chip scritto a mano in prova_segno.sh (revisione gstack del giro 1, M1): il registro
// dell'uscita q ha nel FNX-IR un nome con `"`, `\`, `?` e un byte di controllo, e il file .fnxm sta in una cartella con
// spazio e virgolette. q deve essere d del ciclo prima per tutti i cicli.
module tb;
  reg clk = 0;
  reg [7:0] d = 0, prima = 0;
  wire [7:0] q;
  integer ciclo = 0, errori = 0;
  strano dut (.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  always @(posedge clk) begin
    prima <= d;
    d <= d * 8'd13 + 8'd7;
    ciclo <= ciclo + 1;
  end
  always @(negedge clk) begin
    if (ciclo > 0 && q !== prima) errori++;
    if (ciclo == 200) begin
      $display("tb_strano: %0d cicli, %0d errori", ciclo, errori);
      if (errori) $fatal(1, "tb_strano: ERRORE");
      $finish;
    end
  end
endmodule
