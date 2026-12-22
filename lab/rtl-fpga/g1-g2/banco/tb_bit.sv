// Banco di prova di G1 per chip/bit_dentro.v (revisori del giro 9): d cambia a ogni fronte con un passo che prende
// tutti i valori; il chip in Verilator e il guscio generato devono dare lo stesso file.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0;
  reg [7:0] d = 0;
  wire [7:0] q;
  wire [15:0] r;
  integer fd, ciclo = 0, cicli;
  string file;
  bd dut (.clk(clk), .d(d), .q(q), .r(r));
  initial begin
    if (!$value$plusargs("CICLI=%d", cicli)) cicli = 200;
    if (!$value$plusargs("TRACCIA=%s", file)) file = "traccia.txt";
    fd = $fopen(file, "w");
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin ciclo <= ciclo + 1; d <= d * 8'd5 + 8'd37; end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h\n", ciclo, d, q, r);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_bit: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
