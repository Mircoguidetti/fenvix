// top=t
module t(input clk, input [15:0] a, input [3:0] n, output reg [15:0] y, output reg [4:0] c, output reg [15:0] w); reg [15:0] s; integer i; reg done;
 always @* begin s=a; if (n[0]) s={s[14:0],1'b0}; if (n[1]) s=s<<2; if (n[2]) s=s<<4; if (n[3]) s=s<<8; y=s; end
 always @* begin c=0; done=0; i=15; while (i>=0 && !done) begin if (a[i]) done=1; else c=c+1; i=i-1; end end
 always @(posedge clk) begin : x reg [15:0] t; t=a; repeat (4) t=(t>>1)^(t[0]?16'hB400:16'h0); w<=t; end endmodule
