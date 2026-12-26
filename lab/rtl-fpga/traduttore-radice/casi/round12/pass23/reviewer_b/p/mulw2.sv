module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [127:0] f={64'd0,w,w}*{64'd0,w,~w}; assign y=f[127:64]; logic [127:0] z; always_comb begin z=0; for(int k=0;k<64;k++) if(k<32?~w[k]:w[k-32]) z+={64'd0,w,w}<<k; end assign r=z[127:64];

endmodule
