module tb; logic clk=0, ready; logic [3:0] d=3, q;
 t1 dut(.clk(clk), .d(d), .ready(ready), .q(q));
 initial $display("ready at time 0: %b", ready);
 initial if (!ready) begin @(posedge ready); $display("waited for ready until %0t", $time); end
 initial begin repeat(2) begin #5 clk=1; #1 $display("q %0d ready %b", q, ready); #4 clk=0; d=d+1; end $finish; end
endmodule
