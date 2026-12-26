module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic [7:0] x); logic [1:0][3:0] v; v=x; return 8'(v>>2); endfunction localparam K=f(8'hf0); assign y=K; assign r=8'h3c;

endmodule
