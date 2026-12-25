module tb;
  reg clk, rst = 1; reg [7:0] d = 3; wire ready; wire [7:0] ver, st, q; integer n = 0, h = 0, v = 0, x = 0, y = 0;
  pf dut(.*);
  initial begin clk = 1; forever #5 clk = ~clk; end
  always @(posedge ready) n = n + 1;
  always @(posedge dut.ready) h = h + 1;
  always @(ver) v = v + 1;
  always @(st) x = x + 1;
  always @(dut.st) y = y + 1;
  initial begin $display("t0 %b %h %0d %0d, %b %h %0d", ready, ver, st, q, dut.ready, dut.ver, dut.st); #12 rst = 0; #30 $display("n %0d h %0d v %0d x %0d y %0d q %0d", n, h, v, x, y, q); $finish; end
endmodule
