module t(input clk, input signed [3:0] s, input [3:0] u, input [1:0] p, input signed [1:0] sp, input signed [32:0] s33, output logic [15:0] a,b,c,d,f, output logic [64:0] g);
 always_comb begin a=(s**p)+16'd0; b=(s**sp)+16'd0; c=(s**p)+16'sd0; d=s**p; f=u**p; g=(s33**p)+65'd0; end
endmodule
