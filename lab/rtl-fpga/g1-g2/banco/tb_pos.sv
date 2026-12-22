// Banco di prova di G1 per chip/pos.v: collega le porte per posizione e a ogni discesa del clock scrive q, k, e.
// Con +define+SCRIVI_K al tempo 12 fa `force dut.k = 8'h01` e al tempo 32 `release`: il chip, dove k è un registro,
// tiene 01 e q cambia passo; il guscio, dove k è una costante, deve fermarsi con un messaggio al fronte dopo.
// Uso: Vtb +CICLI=N +TRACCIA=file
module tb;
  reg clk = 0;
  reg [7:0] d = 0;
  wire [7:0] q, k;
  wire e;
  pos dut (clk, q, d, k, e);
  longint unsigned x = 64'hA0761D6478BD642F;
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
`ifdef SCRIVI_K
  initial begin #12 force dut.k = 8'h01; #20 release dut.k; end
`endif
  always #5 clk = ~clk;
  always @(posedge clk) begin
    ciclo <= ciclo + 1;
    d <= caso();
  end
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %b\n", ciclo, q, k, e);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_pos: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
