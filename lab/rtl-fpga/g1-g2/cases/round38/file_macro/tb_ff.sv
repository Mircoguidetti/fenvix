module tb; logic clk=0; logic [7:0] d=4; wire [7:0] q; ff dut(.clk(clk),.d(d),.q(q)); initial begin #3 clk=1; #2 $display("q %h %s", q, ff_pkg::F); $finish; end endmodule
