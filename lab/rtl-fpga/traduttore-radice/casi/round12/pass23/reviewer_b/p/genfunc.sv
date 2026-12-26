module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
genvar g; generate for (g=0;g<4;g++) begin: G function automatic [7:0] f(input [7:0] x); return x*g+1; endfunction assign y[g*8+:8]=f(a); assign r[g*8+:8]=8'(a*g)+8'd1; end endgenerate assign y[63:32]=0; assign r[63:32]=0;

endmodule
