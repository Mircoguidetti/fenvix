module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
generate genvar i1; for(i1=0;i1<4;i1=i1+1) begin: g localparam E=(i1==0)?1:g_f(i1); wire [E-1:0] v; assign v=a; assign y[i1*8+:8]=v; end endgenerate function automatic int g_f(int n); return n<2?2:n*g_f(n-1); endfunction assign y[63:32]=0; assign r={2'b0,a[5:0],2'd0,a[3:0]&4'h3,2'b0,6'd0,a[1:0],7'd0,a[0]}|({40'd0,4'd0}|(64'd0));

endmodule
