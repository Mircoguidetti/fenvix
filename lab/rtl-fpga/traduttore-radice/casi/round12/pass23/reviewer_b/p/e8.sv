module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(int n); logic [7:0] m[4]; m='{default:0}; m[n]=8'hff; return m[0]^m[1]; endfunction localparam logic [7:0] K=f(4),L=f(5); assign y={K,L}; assign r=0;

endmodule
