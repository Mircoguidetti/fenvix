module q2(input clk, input [4:0] b, input s, output reg [9:0] y, output reg z);
 function [4:0] f(input [4:0] b, input s);
 integer i;
 begin if (s) f = b;
 else for (i=0;i<5;i=i+1) f[i]=^(b>>i);
 end endfunction always @(posedge clk) begin y <= {f(b,s), f(~b,!s)};
 z <= f(b,s) == 5'd3;
 end endmodule
