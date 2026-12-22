// Banco di prova di G1 per chip/vecchio.v: scrive al tempo 1 (prima del primo fronte) e a ogni discesa del clock le
// uscite e alcuni bit letti con il nome gerarchico (dut.r[0], dut.r[7], dut.s[1], dut.s[8]). Il chip in Verilator e il
// guscio generato devono dare lo stesso file.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0, rst = 0;
  reg [7:0] d = 0;
  wire [7:0] q, r, s;
  vecchio dut (.clk(clk), .rst(rst), .d(d), .q(q), .r(r), .s(s));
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
    #1 $fwrite(fd, "t1 %h %h %h %b%b%b%b\n", q, r, s, dut.r[0], dut.r[7], dut.s[1], dut.s[8]);
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    rst <= (ciclo > 3) && (caso() % 50 == 0);
    d <= caso();
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h %b%b%b%b\n", ciclo, q, r, s, dut.r[0], dut.r[7], dut.s[1], dut.s[8]);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_vecchio: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
