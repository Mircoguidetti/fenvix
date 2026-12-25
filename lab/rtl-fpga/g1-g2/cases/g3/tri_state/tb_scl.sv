module tb; reg clk = 0; reg go = 1; wire scl, busy; integer n;
  pullup p(scl);
  scl_o dut(.*); always #5 clk = ~clk;
  initial begin for (n = 0; n < 8; n = n + 1) begin #10 $display("%0t scl %b busy %b", $time, scl, busy); end $finish; end
endmodule
