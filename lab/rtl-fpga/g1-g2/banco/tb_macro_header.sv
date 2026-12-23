// Banco di G1 per chip/macro_header/macro_header.v, compilato prima del chip: include lo stesso header.
`include "cfg_mh.vh"
module tb;
  reg clk = 0; reg [7:0] d = 8'h10; wire [7:0] q;
  mh dut(.clk(clk), .d(d), .q(q));
  integer k;
  initial begin
    for (k = 0; k < `MH_CICLI; k = k + 1) begin #5 clk = 1; #5 clk = 0; d = d + 8'h10; end
    $display("tb_mh: %0d cicli, q %h", `MH_CICLI, q);
    $finish;
  end
endmodule
