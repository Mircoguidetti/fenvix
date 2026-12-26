module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
wire w=a[0]&c; always @(posedge w) g<=b; always @(posedge w or posedge a[1]) if (a[1]) h<=0; else h<=b;
endmodule
