module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [3:0] n=0; always @(posedge clk) begin n=n+a[1:0]; if (n>9) n=n-10; g<=n; end always @* h=n*2;
endmodule
