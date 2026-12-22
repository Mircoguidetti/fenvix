// Banco di prova di G1 per chip/largo.v: ingressi a caso (xorshift64 nostro, stessa sequenza in ogni costruzione)
// cambiati con `<=` dopo ogni fronte, reset nei primi 3 cicli e poi nel 2% dei cicli; a ogni discesa del clock scrive
// in un file tutte le uscite a registro (comb no: non è un registro, il guscio la lascia a X). Due costruzioni (chip
// simulato da Verilator e chip dietro il guscio generato) devono dare lo stesso file, riga per riga.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0, rst = 1;
  reg a1 = 0, we = 0;
  reg [6:0] a7 = 0;
  reg [32:0] a33 = 0;
  reg [63:0] a64 = 0;
  reg [64:0] a65 = 0;
  reg [127:0] a128 = 0;
  reg [199:0] a200 = 0;
  reg [3:0] wa = 0, ra = 0;
  wire q1;
  wire [6:0] q7;
  wire [32:0] q33;
  wire [63:0] q64;
  wire [64:0] q65, comb;
  wire [127:0] q128;
  wire [199:0] q200;
  wire [129:0] qm;
  largo dut (.*);

  longint unsigned s = 64'h9E3779B97F4A7C15;
  function automatic longint unsigned caso();
    s ^= s << 13; s ^= s >> 7; s ^= s << 17;
    return s;
  endfunction

  integer fd, ciclo = 0, cicli;
  string file;
  initial begin
    if (!$value$plusargs("CICLI=%d", cicli)) cicli = 2000;
    if (!$value$plusargs("TRACCIA=%s", file)) file = "traccia.txt";
    fd = $fopen(file, "w");
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    rst <= (ciclo < 2) || (caso() % 50 == 0);
    a1 <= caso(); a7 <= caso(); a33 <= caso(); a64 <= caso();
    a65 <= {caso(), caso()}; a128 <= {caso(), caso()}; a200 <= {caso(), caso(), caso(), caso()};
    we <= caso(); wa <= caso(); ra <= caso();
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h %h %h %h %h %h\n", ciclo, q1, q7, q33, q64, q65, q128, q200, qm);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_largo: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
