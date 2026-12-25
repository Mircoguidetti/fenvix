module tb; reg clk=0; reg [7:0] d=0; wire [7:0] q; p6 u(.clk(clk),.d(d),.q(q));
always #5 clk=~clk; integer i; initial begin for(i=0;i<9620;i=i+1) begin @(negedge clk); if (i>=9600&&i<9617) $write("%0d",q[0]); end $display(""); $finish; end endmodule
