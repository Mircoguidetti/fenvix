module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int gg(int n); int a0,b0; void'(0); a0=n; b0=0; while(a0>1) begin b0++; a0=(a0+1)/2; end return b0; endfunction localparam C=gg(9),D=gg(16),E=gg(1); assign y={8'(C),8'(D),8'(E)}; assign r={8'd4,8'd4,8'd0};

endmodule
