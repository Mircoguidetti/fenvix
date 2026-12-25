module tb; logic clk=0, rst=1, tick; logic [7:0] q; lat dut(.*); always #5 clk=~clk;
 always @(posedge tick) $display("tick %0t %0d", $time, q); initial begin #22 rst=0; #1100 $display("%0d %0d", q, `T_US); $finish; end endmodule
