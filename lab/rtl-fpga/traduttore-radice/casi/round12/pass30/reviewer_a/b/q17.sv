module q17(input clk, input [70:0] b, output reg [79:0] y, output reg z);
 function [70:0] f(input [70:0] b);
 begin f[31:0]=b[70:39];
 f[63:32]=b[31:0];
 f[70:64]=b[38:32];
 end endfunction always @(posedge clk) begin y <= {9'd0,f(b)};
 z <= ^f(b);
 end endmodule
