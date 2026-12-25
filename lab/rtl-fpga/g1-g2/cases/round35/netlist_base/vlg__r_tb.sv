module tb; reg clk = 0, rst = 1, en = 1; wire [2:0] q; vlg dut(clk, rst, en, q); always #5 clk = ~clk; initial begin #33 $display("cnt %0d", dut.count_reg); $finish; end endmodule
