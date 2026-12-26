module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [0:7] p; assign p=a; assign y={p[1:3],p[i[1:0] +:3], p[4+i[1:0] -:3]}; logic [2:0] q,s; always_comb begin for(int k=0;k<3;k++) begin q[2-k]=a[7-(i[1:0]+k)]; s[2-k]=a[7-(4+i[1:0]-2+k)]; end r={a[6:4],q,s}; end

endmodule
