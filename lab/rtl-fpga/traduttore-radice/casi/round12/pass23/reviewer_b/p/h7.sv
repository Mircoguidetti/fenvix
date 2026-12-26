module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [7:0] x); if (x==8'b1xxx_0000) return 1; else return 2; endfunction localparam K=f(8'h80); assign y=K; assign r=2;

endmodule
