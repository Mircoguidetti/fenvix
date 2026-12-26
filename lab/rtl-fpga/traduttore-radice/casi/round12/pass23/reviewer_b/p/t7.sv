module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] t; {t[3:0],t[7:4]}=x; return t; endfunction localparam K=f(8'h1b); assign y=K; assign r=8'hb1;

endmodule
