`timescale 1ns/1ps
module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; d9 u(.clk(clk),.d(d),.q(q));
always #5 clk=~clk; initial begin repeat(4) begin @(posedge clk); #1 $display("%0t q %0d",$time,q); #8.5 d=d+7; end $finish; end endmodule
