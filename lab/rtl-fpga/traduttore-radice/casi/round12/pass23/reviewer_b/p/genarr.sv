module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
genvar g; logic [7:0] q; generate for(g=0;g<8;g=g+1) begin: G wire x; if (g%3==0) assign x=a[g]; else if(g==4) assign x=b[g]; else assign x=G[g-1].x^a[g]; assign q[g]=x; end endgenerate
assign y=q; assign r={a[7]^a[6],a[6],b[4]^a[5],b[4],a[3],a[0]^a[1]^a[2],a[0]^a[1],a[0]};

endmodule
