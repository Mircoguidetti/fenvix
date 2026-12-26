module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] m[0:11]; integer i; initial for (i=0;i<12;i=i+1) m[i]=i; always @(posedge clk) if (c) m[a[3:0]]<=b; always @* h=b[3:0]<12?m[b[3:0]]:0; always @* g=h;
endmodule
