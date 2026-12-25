// Names, types and values read on the DUT's enum ports.
module tb;
  import enum_port_pkg::*;
  logic clk = 0;
  st_t d = STOP;
  b_t e = B0;
  logic [1:0] n;
  st_t p, k;
  b_t b;
  enum_port dut(.clk(clk), .d(d), .e(e), .p(p), .b(b), .k(k), .n(n));
  initial begin
    $write("tb_enum_port: %s %s", dut.p.name(), dut.b.name());
    #5 clk = 1;
    #5 $write(" %s %s %s %p %s %s n %0d", dut.p.name(), dut.d.name(), dut.k.name(), dut.p, dut.b.name(), dut.e.name(), n);
    $display(" %s %s", $typename(dut.p), $typename(dut.b));
    $finish;
  end
endmodule
