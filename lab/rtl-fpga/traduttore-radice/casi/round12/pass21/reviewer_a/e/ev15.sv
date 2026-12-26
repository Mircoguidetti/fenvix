module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg t=0; always @(posedge clk) t=~t; always @(posedge t) g<=g+a; always @(posedge clk) h<=h+b;
endmodule
