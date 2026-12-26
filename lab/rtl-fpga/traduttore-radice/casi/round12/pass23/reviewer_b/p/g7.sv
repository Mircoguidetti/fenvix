module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [15:0] f(input logic [7:0] x); f={<<{x}}; endfunction localparam logic [15:0] K=f(8'h13); assign y=K; assign r=16'hc800;

endmodule
