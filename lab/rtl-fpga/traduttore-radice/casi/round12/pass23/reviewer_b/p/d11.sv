module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); return (x!=?4'b1??1) ? 3:1; endfunction localparam K=f(4'b1011); assign y={K, (4'b1011==?4'b1??1)}; assign r=3;

endmodule
