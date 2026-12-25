module tb; reg clk=0; wire [7:0] q; core_top d(clk,q);
 always #5 clk=~clk;
 initial begin #42 $display("q %h", q); $finish; end
endmodule
