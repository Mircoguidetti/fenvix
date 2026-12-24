module tb; reg clk = 0, rst = 1; reg [7:0] d = 9; wire [7:0] q; wire err; wire [15:0] version; integer n = 0, h = 0;
 vr dut(.*); always #5 clk = ~clk; always @(version) n = n + 1; always @(err) h = h + 1;
 initial begin $display("t0 %h %b", version, err); #12 rst = 0; #20 $display("q %0d version %h err %b changes %0d %0d", q, version, err, n, h); $finish; end endmodule
