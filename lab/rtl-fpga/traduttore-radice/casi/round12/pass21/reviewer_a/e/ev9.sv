module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg en=0; always_latch if (!clk) en=c; wire gk=clk&en; always @(posedge gk) g<=a; always @(posedge clk) if (en) h<=b;
endmodule
