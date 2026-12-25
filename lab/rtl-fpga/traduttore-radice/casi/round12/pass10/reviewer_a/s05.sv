module s05(input clk, input [63:0] a, b, input v, output reg [127:0] q, output reg [63:0] qq, rr);
 reg [127:0] pp; reg [64:0] rem; reg [63:0] quo; integer i;
 always @* begin pp = 0; for (i=0;i<64;i=i+1) if (b[i]) pp = pp + ({64'b0,a} << i); rem = 0; quo = 0; for (i=63;i>=0;i=i-1) begin rem = {rem[63:0], a[i]}; if (rem >= {1'b0,b}) begin rem = rem - {1'b0,b}; quo[i] = 1; end end end
 always @(posedge clk) if (v) begin q <= pp; qq <= quo; rr <= rem[63:0]; end endmodule