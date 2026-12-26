module t(input clk, input [127:0] d, input rst, output reg [31:0] y);
function automatic [31:0] f(input [31:0] c, input [127:0] d); reg fb; integer i; begin for (i=127;i>=0;i=i-1) begin fb=c[31]^d[i]; c={c[30:0],1'b0}^({32{fb}}&32'h04c11db7); end f=c; end endfunction
always @(posedge clk) if (rst) y<='1; else y<=f(y,d); endmodule
