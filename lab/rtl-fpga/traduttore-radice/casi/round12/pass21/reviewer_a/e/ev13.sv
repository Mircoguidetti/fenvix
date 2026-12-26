module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] m[0:5]; integer i; initial for (i=0;i<6;i=i+1) m[i]=i; always @(posedge clk) begin for (i=5;i>0;i=i-1) m[i]<=m[i-1]; m[0]<=a; end always @* begin g={m[5],m[4],m[3],m[2]}; h={m[1],m[0]}; end
endmodule
