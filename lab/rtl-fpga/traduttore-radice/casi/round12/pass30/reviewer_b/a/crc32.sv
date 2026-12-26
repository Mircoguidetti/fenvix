// t - clk=2
module t(input clk, rst, input vld, input [31:0] d, input [3:0] keep, output reg [31:0] crc, output [31:0] fcs, output ok);
 function automatic [31:0] step(input [31:0] c, input [7:0] b); integer i; reg [31:0] x; begin x=c; for(i=0;i<8;i=i+1) x = (x[0]^b[i]) ? (x>>1)^32'hEDB88320 : x>>1; step=x; end endfunction
 reg [31:0] n; integer j; always @* begin n = crc; for(j=0;j<4;j=j+1) if (keep[j]) n = step(n, d[8*j +: 8]); end
 always @(posedge clk) if (rst) crc <= '1; else if (vld) crc <= n;
 assign fcs = ~32'({<<8{crc}}); assign ok = crc == 32'hDEBB20E3;
endmodule
