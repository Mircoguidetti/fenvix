// t - clk=2
module t(input clk, input [31:0] k, input wr, input [2:0] a, output reg [7:0] hit, output reg [2:0] ix, output reg v); reg [31:0] c[0:7]; integer i; always @* begin ix=0; v=0; for(i=0;i<8;i=i+1) begin hit[i]=c[i]==k; if(hit[i]) begin ix=i; v=1; end end end always @(posedge clk) if(wr) c[a]<=k; endmodule
