module tb; logic clk=0; logic [7:0] d=1, q; lm dut(.*);
 initial begin #5 clk=1; #5 lm_pkg::note("after one edge"); $display("base %0d q %0d", lm_pkg::ERR_BASE, q);
  if (q != d + 8'(lm_pkg::ERR_BASE)) $display("FAIL"); else $display("PASS"); $finish; end endmodule
