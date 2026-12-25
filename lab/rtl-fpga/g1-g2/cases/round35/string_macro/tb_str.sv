module tb; reg clk=0; wire [7:0] q; str d(clk,q);
initial begin repeat(3) begin #5 clk=1; #5 clk=0; end $display("q %0d",q); $finish; end endmodule
