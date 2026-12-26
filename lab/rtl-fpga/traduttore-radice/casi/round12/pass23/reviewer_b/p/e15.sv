module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
genvar g; for(g=0;g<4;g++) begin: G function automatic logic [3:0] f(int n); f=0; f[n]=1; endfunction localparam logic [3:0] K=f(g+2); assign y[g*4+:4]=K; end assign y[63:16]=0; assign r=16'h0084;

endmodule
