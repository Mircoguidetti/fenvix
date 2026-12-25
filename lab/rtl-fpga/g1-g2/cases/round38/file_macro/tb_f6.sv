module tb; reg clk=0, rst=1; reg [3:0] d=3; wire [3:0] q; f6 u(.clk(clk),.rst(rst),.d(d),.q(q));
always #5 clk=~clk; initial begin repeat(2) @(negedge clk); rst=0; repeat(4) begin @(negedge clk); $display("q %0d",q); end $finish; end endmodule
