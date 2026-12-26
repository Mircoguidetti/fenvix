module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [31:0] z; always @(clk or a or c) if (!clk) z=a; always @(posedge clk) g<=z; always @* if (clk) h=z;
endmodule
