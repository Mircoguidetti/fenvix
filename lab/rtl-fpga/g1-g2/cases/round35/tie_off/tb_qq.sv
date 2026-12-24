module tb; reg clk = 0, rst = 1; reg [7:0] d = 9; wire [7:0] q; wire irq; integer n = 0, h = 0;
 qq dut(.*); always #5 clk = ~clk; always @(irq) n = n + 1; always @(dut.irq) h = h + 1;
 initial begin $display("t0 irq %b %b", irq, dut.irq); #12 rst = 0; #20 $display("q %0d irq %b changes %0d %0d", q, irq, n, h); $finish; end endmodule
