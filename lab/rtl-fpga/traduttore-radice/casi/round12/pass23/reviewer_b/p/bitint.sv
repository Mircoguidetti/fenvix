module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
bit signed [3:0] p; shortint q; longint l; byte unsigned u; always_comb begin p=a; q=p*1000; l=q*100000; u=p; y=l+u; end logic signed [3:0] pp; logic signed [15:0] qq; logic signed [31:0] ll; assign pp=a[3:0]; assign qq=16'(pp*32'sd1000); assign ll=qq*32'sd100000; assign r=64'(ll)+{56'd0,{4{pp[3]}},pp};

endmodule
