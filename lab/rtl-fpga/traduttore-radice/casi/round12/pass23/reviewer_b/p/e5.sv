module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(int n); f=0; f[n+:4]=4'hf; endfunction localparam logic [7:0] K=f(6),L=f(9); assign y={K,L}; assign r=16'hc000;

endmodule
