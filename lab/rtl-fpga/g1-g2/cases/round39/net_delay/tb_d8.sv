module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; d8 u(.clk(clk),.d(d),.q(q));
always #50 clk=~clk; initial begin repeat(3) begin @(posedge clk); #3 $display("t+3 q %0d",q); @(negedge clk) $display("neg q %0d",q); d=d+7; end $finish; end endmodule
