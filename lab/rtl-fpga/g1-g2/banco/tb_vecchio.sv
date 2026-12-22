// Banco di prova di G1 per chip/vecchio.v: scrive al tempo 0 (q e r, che hanno il valore iniziale nella dichiarazione;
// s lo ha in un `initial` e al tempo 0 sarebbe una corsa fra due `initial`), al tempo 1 (prima del primo fronte) e a ogni
// discesa del clock le uscite, alcuni bit letti con il nome gerarchico (dut.r[0], dut.r[7], dut.s[1], dut.s[8]) e il
// confronto con segno dut.m < 0. Il chip in Verilator e il guscio generato devono dare lo stesso file.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0, rst = 0;
  reg [7:0] d = 0;
  wire [7:0] q, r, s, m;
  // valori al tempo 0, presi da un `initial` a parte messo prima dell'istanza: al tempo 0 l'ordine fra gli `initial`
  // del banco e quello del guscio non è fissato dallo standard; con questo ordine Verilator 5.054 esegue prima questo
  // (revisore esterno del giro 2, prova t0; prova_vecchio.sh controlla che un guscio senza valore iniziale dia 00)
  reg [7:0] q0, r0;
  initial begin q0 = q; r0 = r; end
  vecchio dut (.clk(clk), .rst(rst), .d(d), .q(q), .r(r), .s(s), .m(m));
  longint unsigned x = 64'h9E3779B97F4A7C15;
  function automatic longint unsigned caso();
    x ^= x << 13; x ^= x >> 7; x ^= x << 17;
    return x;
  endfunction
  integer fd, ciclo = 0, cicli;
  string file;
  initial begin
    if (!$value$plusargs("CICLI=%d", cicli)) cicli = 2000;
    if (!$value$plusargs("TRACCIA=%s", file)) file = "traccia.txt";
    fd = $fopen(file, "w");
    $fwrite(fd, "t0 %h %h\n", q0, r0);
    #1 $fwrite(fd, "t1 %h %h %h %h %b%b%b%b%b\n", q, r, s, m, dut.r[0], dut.r[7], dut.s[1], dut.s[8], dut.m < 0);
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    rst <= (ciclo > 3) && (caso() % 50 == 0);
    d <= caso();
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h %h %b%b%b%b%b\n", ciclo, q, r, s, m, dut.r[0], dut.r[7], dut.s[1], dut.s[8], dut.m < 0);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_vecchio: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
