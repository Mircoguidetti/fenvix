module tb; reg clk=0; reg [3:0] in=4'hf; wire [3:0] mask,y; fc dut(.*);
 initial begin force dut.mask = 4'hc; #3 $display("%0d y%h m%h",$time,y,mask); release dut.mask; #1 $display("%0d y%h m%h",$time,y,mask);
 repeat(3) begin #5 clk=1; #1 $display("%0d y%h m%h",$time,y,mask); #4 clk=0; end $finish; end endmodule
