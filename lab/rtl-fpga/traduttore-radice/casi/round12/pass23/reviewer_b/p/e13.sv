module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(logic [3:0] n); f=0; f[n]=1; endfunction localparam logic [7:0] K=f(9); assign y=K; assign r=0;

endmodule
