module tb; reg clk=0; wire [7:0] q; top dut(.clk(clk),.q(q));
 always #5 clk=~clk;
 initial begin #42 $display("t=%t q=%0d %0d", $time, q, $time); $printtimescale; $finish; end
endmodule
