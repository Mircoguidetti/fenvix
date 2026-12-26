module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic [1:0] d); f=0; for(int k=0;k<8;k+=3) f[k+:3]={3{d[0]}}; endfunction localparam logic [7:0] K=f(3); assign y=K; assign r=255;

endmodule
