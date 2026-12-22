// Banco di prova di G1 per chip/bl.v (revisore esterno del giro 5): q[0] del chip fa da clock a un'altra istanza (cb,
// scritta qui, sempre in Verilator) e a un processo del banco (`@(posedge q[0])`); tutti e due prendono d, che il
// banco cambia con `<=` al fronte di clk. Il chip in Verilator e il guscio generato devono dare lo stesso file.
// Uso: Vtb +CICLI=N +TRACCIA=file
module cb(input clk, input [7:0] d, output [7:0] r);
  reg [7:0] rr = 8'h00;
  always @(posedge clk) rr <= d;
  assign r = rr;
endmodule
module tb;
  reg clk = 0;
  reg [7:0] d = 0, preso = 0;
  wire [7:0] q, r;
  integer fd, ciclo = 0, cicli;
  string file;
  bl dut (.clk(clk), .q(q));
  cb altra (.clk(q[0]), .d(d), .r(r));
  initial begin
    if (!$value$plusargs("CICLI=%d", cicli)) cicli = 200;
    if (!$value$plusargs("TRACCIA=%s", file)) file = "traccia.txt";
    fd = $fopen(file, "w");
  end
  always #5 clk = ~clk;
  always @(posedge clk) begin ciclo <= ciclo + 1; d <= d + 8'd3; end
  always @(posedge q[0]) preso <= d;
  always @(negedge clk) begin
    $fwrite(fd, "%0d %h %h %h\n", ciclo, q, r, preso);
    if (ciclo == cicli) begin
      $fclose(fd);
      $display("tb_bl: %0d cicli, traccia in %s", cicli, file);
      $finish;
    end
  end
endmodule
