// Banco di prova di G1 per chip/tipi.v: a ogni discesa del clock scrive le uscite, alcuni bit letti con il nome
// gerarchico (dut.a[1], dut.qa[8], dut.qb[0], dut.qe[0], dut.qt[0], dut.qs[2], dut.q1[0]) e il confronto con segno
// dut.qs < 0. Il chip in Verilator e il guscio generato devono dare lo stesso file. Con +define+SENZA_Q1 non legge
// dut.q1[0] (un guscio con q1 senza intervallo non si costruirebbe).
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0;
  reg [7:0] a = 0;
  wire [7:0] qa, qb;
  wire [2:0] qe;
  wire [3:0] qt, qs;
  wire q1;
  tipi dut (.clk(clk), .a(a), .qa(qa), .qb(qb), .qe(qe), .qt(qt), .qs(qs), .q1(q1));
  longint unsigned x = 64'hD1B54A32D192ED03;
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
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    a <= caso();
  end
  always @(negedge clk) begin
`ifdef SENZA_Q1
    $fwrite(fd, "%0d %h %h %h %h %h %h %b%b%b%b%b%b%b\n", ciclo, qa, qb, qe, qt, qs, q1, dut.a[1], dut.qa[8],
            dut.qb[0], dut.qe[0], dut.qt[0], dut.qs[2], dut.qs < 0);
`else
    $fwrite(fd, "%0d %h %h %h %h %h %h %b%b%b%b%b%b%b%b\n", ciclo, qa, qb, qe, qt, qs, q1, dut.a[1], dut.qa[8],
            dut.qb[0], dut.qe[0], dut.qt[0], dut.qs[2], dut.q1[0], dut.qs < 0);
`endif
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_tipi: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
