module t(input clk, input en, input [3:0] a, input [7:0] d, output reg [7:0] q); 
reg e; reg gate [0:3]; always_latch if(!clk) e=gate[a[1:0]]; always @(posedge clk) gate[a[3:2]]<=en; wire g=clk&e; always @(posedge g) q<=d; endmodule
