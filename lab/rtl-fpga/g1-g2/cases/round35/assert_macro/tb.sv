`include "asrt.vh"
module tb; logic clk = 0; logic [7:0] q; chip_a dut(.*); always #5 clk = ~clk;
 `PCHECK($bits(q) == 8, "width")
 initial begin #42; $display("q=%0d", q); $finish; end
endmodule
