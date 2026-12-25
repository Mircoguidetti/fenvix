module tb; logic clk=0, ready; logic [3:0] d=3, q; int n=0;
 t1 dut(.clk(clk), .d(d), .ready(ready), .q(q));
 always @(posedge ready) begin n++; $display("%0t ready up", $time); end
 initial begin repeat(2) begin #5 clk=1; #1 $display("q %0d ready %b n %0d", q, ready, n); #4 clk=0; d=d+1; end $finish; end
endmodule
