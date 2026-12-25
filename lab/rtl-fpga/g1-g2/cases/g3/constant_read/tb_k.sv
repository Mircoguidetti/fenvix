module tb; reg clk = 0; reg [3:0] in = 4'hf; wire [3:0] mask, y, q; k dut(clk, in, mask, y, q); always #5 clk = ~clk;
 initial begin #12 $display("%0t y%h m%h", $time, y, mask); force dut.mask = 4'hc; #1 $display("%0t y%h m%h", $time, y, mask); release dut.mask; #1 $display("%0t y%h m%h", $time, y, mask); #20 $display("%0t y%h m%h q%h", $time, y, mask, q); $finish; end endmodule
