module tb; reg clk=0, rst=0; reg [15:0] d=3; wire [15:0] q; tg u(.clk(clk),.rst(rst),.d(d),.q(q));
always #50 clk=~clk; initial begin repeat(4) begin @(posedge clk); #3 $display("t+3 q %0d",q); @(negedge clk); $display("neg q %0d",q); end $finish; end endmodule
