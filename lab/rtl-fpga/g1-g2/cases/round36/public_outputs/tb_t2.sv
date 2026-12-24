module tb; logic clk=0, ready; logic [3:0] d=3, q, g; int n=0;
 t2 dut(.clk(clk), .d(d), .ready(ready), .q(q), .g(g));
 always @(posedge dut.ready) begin n++; $display("%0t ready up", $time); end
 always @(dut.g) $display("%0t g %h", $time, dut.g);
 initial begin repeat(2) begin #5 clk=1; #1 $display("q %0d ready %b n %0d", q, ready, n); #4 clk=0; d=d+1; end $finish; end
endmodule
