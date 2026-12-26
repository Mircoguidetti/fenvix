module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [3:0] f(input logic [3:0] x); unique if (x>2) return 1; else if (x>5) return 2; else return 3; endfunction localparam K=f(9); assign y=K; assign r=1;

endmodule
