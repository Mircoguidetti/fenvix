module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] x=0,y=0; always @(posedge clk) begin x<=y; y<=x+a; end always @(negedge clk) begin g<=x; h<=y; end
endmodule
