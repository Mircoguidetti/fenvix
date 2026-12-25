module tb; reg clk=0; wire [7:0] q; tin d(clk,q);
initial begin repeat(3) begin #5 clk=1; #5 clk=0; end $display("q %0d t %0t %0d",q,$time,$time); $printtimescale(d); $finish; end endmodule
