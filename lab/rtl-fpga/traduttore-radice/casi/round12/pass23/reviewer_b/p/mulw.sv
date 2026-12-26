module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [70:0] p; assign p={a,w,w[30:0]}; assign y=64'((p*p)>>7); logic [70:0] z; always_comb begin z=0; for(int k=0;k<71;k++) if(p[k]) z+=p<<k; end assign r=z>>7;

endmodule
