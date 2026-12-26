module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,p; logic signed [3:0] s; assign s=a[3:0];
always_comb begin q=0; q[s +: 4]=b[3:0]; end
always_comb begin p=0; for(int k=0;k<4;k++) if (int'(s)+k>=0 && int'(s)+k<8) p[3'(int'(s)+k)]=b[k]; end
assign y=q; assign r=p;

endmodule
