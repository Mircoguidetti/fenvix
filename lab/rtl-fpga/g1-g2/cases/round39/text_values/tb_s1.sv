module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; s1 u(.clk(clk),.d(d),.q(q)); initial $display("A %f", s1_pkg::A);
always #5 clk=~clk; initial begin repeat(3) begin @(negedge clk); $display("q %0d",q); d=d+7; end $finish; end endmodule
