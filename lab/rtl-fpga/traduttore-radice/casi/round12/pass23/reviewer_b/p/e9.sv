module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(int n); struct packed {logic [3:0] a,b;} s; s=0; s.b[n]=1; return s; endfunction localparam logic [7:0] K=f(4),L=f(1); assign y={K,L}; assign r=2;

endmodule
