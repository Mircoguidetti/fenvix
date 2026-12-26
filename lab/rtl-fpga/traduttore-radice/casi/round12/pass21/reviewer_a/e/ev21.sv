module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [7:0] ck=0; always @(posedge clk) ck<=ck+1; reg [7:0] p=0; always @(posedge ck[0]) p<=p+1; always @(posedge ck[1]) g<=p; always @(posedge clk) h<=p;
endmodule
