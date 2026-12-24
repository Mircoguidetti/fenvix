module tb; logic clk=0, d=1, e=1, q; r5 dut(.*); initial begin #5 clk=1; #5 $display("%b", q); $finish; end endmodule
