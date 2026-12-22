// Banco di prova di G1 per chip/vecchio.v (revisore esterno del giro 3): al tempo 12, fra due fronti, scrive da fuori
// l'uscita a registro q (`dut.q = 8'h40`). Il chip in Verilator va avanti da 0x40; il guscio, che ha il registro nel
// motore, deve fermarsi con un messaggio al fronte dopo e non dare valori sbagliati.
module tb;
  reg clk = 0, rst = 0;
  reg [7:0] d = 1;
  wire [7:0] q, r, s, m;
  vecchio dut (.clk(clk), .rst(rst), .d(d), .q(q), .r(r), .s(s), .m(m));
  integer ciclo = 0;
  always #5 clk = ~clk;
  initial #12 dut.q = 8'h40;
  always @(posedge clk) ciclo <= ciclo + 1;
  always @(negedge clk) begin
    $display("tb_scrivi: ciclo %0d q %h", ciclo, q);
    if (ciclo == 4) $finish;
  end
endmodule
