module tb; reg clk = 0; reg [3:0] req; wire idle; wire [3:0] q; integer n = 0; i1 dut(clk, req, idle, q); always #5 clk = ~clk;
 initial req = 4'h5; always @(idle) n = n + 1;
`ifdef MORE
 always @(posedge clk) if (idle === 1'bx) $display("never"); always @(negedge clk) if (idle === 1'bx) $display("never");
 always @(idle) if (idle === 1'bx) $display("never");
`endif
 initial begin #1 $display("idle %b changes %0d", idle, n); $finish; end endmodule
