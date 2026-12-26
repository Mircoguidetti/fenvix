module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [15:0] s; logic t[16]; always_ff @(posedge clk) {s,y[0]}<={a[0],s}; always_ff @(posedge clk) begin t[15]<=a[0]; for(int k=0;k<15;k++) t[k]<=t[k+1]; r[0]<=t[0]; end assign y[63:1]=0; assign r[63:1]=0;

endmodule
