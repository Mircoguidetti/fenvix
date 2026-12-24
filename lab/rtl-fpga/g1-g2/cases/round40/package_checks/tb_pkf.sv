module tb; reg clk=0; reg [1:0] op=0; wire [7:0] q; pkf u(clk,32'h4000_0004,op,8'd9,8'd4,q);
initial begin for (int i=0;i<6;i++) begin op=i; #1 clk=1; #1 clk=0; $display("op %0d q %0d", op, q); end $finish; end endmodule
