module tb; reg clk=0; reg [7:0] d=1; wire [7:0] q; pp u(.clk(clk),.d(d),.q(q)); initial begin repeat(3) begin #1 clk=1; #1 clk=0; $display("%0d",q); end $finish; end endmodule
