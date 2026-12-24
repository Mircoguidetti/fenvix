// a bench without delays (it builds also with --no-timing): one rising edge after the initial blocks
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  vt dut(.clk(clk), .d(d), .q(q));
  initial clk = 1;
  final $display("tb_vt: q %h", q);
endmodule
