module tr #(parameter N=8, W=8)(input [N*W-1:0] a, output [W+$clog2(N)-1:0] s); if (N==1) assign s=a; else begin wire [W+$clog2(N/2)-1:0] l,h; tr #(N/2,W) x(a[N*W/2-1:0],l); tr #(N-N/2,W) z(a[N*W-1:N*W/2],h); assign s=l+h; end endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
tr #(.N(4),.W(8)) u(w,y[9:0]); assign y[63:10]=0; assign r=w[7:0]+w[15:8]+w[23:16]+w[31:24];

endmodule
