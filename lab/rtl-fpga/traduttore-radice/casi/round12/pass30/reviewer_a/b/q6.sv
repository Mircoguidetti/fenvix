module q6(input clk, input [4:0] b, output reg [7:0] y, output reg z);
 function signed [4:0] f(input [4:0] b);
 begin f[4:3]=b[1:0];
 f[2:0]=b[4:2];
 end endfunction always @(posedge clk) begin y <= f(b);
 z <= f(b) < 0;
 end endmodule
