module tb; reg clk=0, en=0; wire co,gc; wire [3:0] q; integer n=0;
 gck dut(.*); always #5 clk=~clk; always @(posedge gc) n=n+1;
 initial begin repeat(8) begin #3 en=~en; $display("%0t %b %b %h",$time,co,gc,q); end #1 $display("%0d",n); $finish; end
endmodule
