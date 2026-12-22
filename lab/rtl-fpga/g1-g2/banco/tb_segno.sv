// Banco di prova di G1 per chip/segno.v: ingressi a caso (xorshift64 nostro), reset nei primi 3 cicli e poi nel 2%.
// Le uscite sono collegate a fili PIÙ LARGHI e senza segno: il valore che arriva al banco è esteso con il segno della
// porta del modulo, quindi un guscio con il segno sbagliato dà una traccia diversa. Anche `a` arriva da un filo più
// stretto con segno (estensione decisa dal banco). A ogni discesa del clock scrive tutte le uscite.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0, rst = 1;
  reg signed [5:0] a6 = 0;
  reg [15:0] b = 0;
  reg [3:0] g = 0;
  wire [31:0] s32, k32;
  wire [15:0] m16, p16;
  wire [3:0] neg4;
  segno dut (.clk(clk), .rst(rst), .a(a6), .b(b), .g(g), .s(s32), .m(m16), .p(p16), .neg(neg4), .k(k32));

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
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    rst <= (ciclo < 2) || (caso() % 50 == 0);
    a6 <= caso(); b <= caso(); g <= caso();
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h %h %h\n", ciclo, s32, m16, p16, neg4, k32);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_segno: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
