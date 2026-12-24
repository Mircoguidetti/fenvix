module tb; logic clk=0; logic [7:0] d=4; wire [7:0] q; t13 dut(.clk(clk),.d(d),.q(q));
 initial begin #3 clk=1; #2 $display("%h %h", q, t13_pkg::f(q,8'd2)); $finish; end
endmodule
