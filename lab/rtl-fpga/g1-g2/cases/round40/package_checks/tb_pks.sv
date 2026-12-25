module tb; reg clk=0; reg [2:0] i=0; wire [3:0] q; pks u(clk,16'hBEEF,i,16'h4321,q);
initial begin for (int k=0;k<8;k++) begin i=k; #1 clk=1; #1 clk=0; $display("i %0d q %h", i, q); end $finish; end endmodule
