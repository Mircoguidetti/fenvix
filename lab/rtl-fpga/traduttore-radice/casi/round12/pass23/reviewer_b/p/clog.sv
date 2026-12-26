module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam A=$clog2(1),B=$clog2(0),C=$clog2(9),D=$clog2(256); assign y={A[7:0],B[7:0],C[7:0],D[7:0],8'($clog2(a))}; logic [7:0] z; always_comb begin z=0; for(int k=0;k<=8;k++) if ((1<<k)<a) z=k+1; end assign r={8'd0,8'd0,8'd4,8'd8,z};

endmodule
