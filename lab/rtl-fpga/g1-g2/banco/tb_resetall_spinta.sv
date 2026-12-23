// banco di chip/resetall_spinta.v (en scollegato)
`timescale 1ns/1ps
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  nd dut(.clk(clk), .d(d), .q(q));   
  always #5 clk = ~clk;
  integer n = 0;
  always @(posedge clk) begin n = n + 1; if (n == 5) begin $display("tb_nd: %0d cicli, q %h", n, q); $finish; end end
endmodule
