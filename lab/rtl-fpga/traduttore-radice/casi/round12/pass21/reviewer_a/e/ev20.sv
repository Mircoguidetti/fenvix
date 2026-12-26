module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] d=0; always @(posedge clk) begin if (c) begin d[a[2:0]]=1; end else d=d>>1; g<=d; end always @(d) h=~d;
endmodule
