// Banco di G1 con due istanze del chip di prova largo, con ingressi diversi (due sequenze xorshift64): ogni istanza
// dietro il guscio deve avere il suo stato (un modello del motore per istanza). Scrive le uscite a registro delle due
// istanze a ogni discesa del clock; chip simulato da Verilator e chip dietro il guscio devono dare lo stesso file.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0;
  integer fd, ciclo = 0, cicli;
  string file;
  initial begin
    if (!$value$plusargs("CICLI=%d", cicli)) cicli = 2000;
    if (!$value$plusargs("TRACCIA=%s", file)) file = "traccia.txt";
    fd = $fopen(file, "w");
  end
  always #5 clk = ~clk;
  always @(posedge clk) ciclo <= ciclo + 1;
  genvar g;
  for (g = 0; g < 2; g = g + 1) begin : ist
    reg rst = 1, a1 = 0, we = 0;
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
    longint unsigned s = 64'h9E3779B97F4A7C15 + 64'(g) * 64'h1234567;
    function automatic longint unsigned caso();
      s ^= s << 13; s ^= s >> 7; s ^= s << 17;
      return s;
    endfunction
    always @(posedge clk) begin
      rst <= (ciclo < 2) || (caso() % 50 == 0);
      a1 <= caso(); a7 <= caso(); a33 <= caso(); a64 <= caso();
      a65 <= {caso(), caso()}; a128 <= {caso(), caso()}; a200 <= {caso(), caso(), caso(), caso()};
      we <= caso(); wa <= caso(); ra <= caso();
    end
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h %h %h %h %h %h | %h %h %h %h %h %h %h %h\n", ciclo,
            ist[0].q1, ist[0].q7, ist[0].q33, ist[0].q64, ist[0].q65, ist[0].q128, ist[0].q200, ist[0].qm,
            ist[1].q1, ist[1].q7, ist[1].q33, ist[1].q64, ist[1].q65, ist[1].q128, ist[1].q200, ist[1].qm);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_largo2: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
