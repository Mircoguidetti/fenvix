module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; f8 u(.clk(clk),.d(d),.q(q));
always #50 clk=~clk; initial begin repeat(4) begin @(posedge clk); #1 $display("%0t q %0d",$time,q); @(negedge clk); #46 d=d+7; end $finish; end endmodule
