module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; logic signed [4:0] s; assign s=$signed({1'b0,i})-5'sd2; assign q=a; assign y={q[s+:4]}; logic [3:0] z; always_comb begin for(int k=0;k<4;k++) z[k]=(int'(s)+k>=0&&int'(s)+k<8)?a[3'(int'(s)+k)]:0; end assign r=z;

endmodule
