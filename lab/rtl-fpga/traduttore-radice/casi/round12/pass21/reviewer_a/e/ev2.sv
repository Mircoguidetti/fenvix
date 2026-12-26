module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always @(posedge a[0]) g<=b; always @(negedge a[0]) h<=b;
endmodule
