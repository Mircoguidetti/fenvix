module tb; reg clk = 0, oe_n = 1, d = 1; wire io, q; pullup (io); pad dut(clk, oe_n, d, io, q); always #5 clk = ~clk;
 initial begin repeat (3) begin #10 $display("%0t oe_n %b d %b io %b", $time, oe_n, d, io); d = ~d; end oe_n = 0; #10 $display("%0t oe_n %b io %b", $time, oe_n, io); $finish; end endmodule
