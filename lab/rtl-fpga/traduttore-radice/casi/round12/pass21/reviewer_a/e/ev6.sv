module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] q=0; always @(posedge clk) q<=q+1; always @(posedge q[1]) g<=g+a; always @(negedge q[1]) h<=h+a;
endmodule
