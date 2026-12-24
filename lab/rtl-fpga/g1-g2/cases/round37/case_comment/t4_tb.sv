module tb; logic clk=0; logic [1:0] d=1; wire [7:0] q; t4 dut(.clk(clk),.d(d),.q(q));
 initial begin #3 clk=1; #2 $display("%h", q); d=2; $display("%h", t4_pkg::f(d)); #1 $display("end"); $finish; end
endmodule
