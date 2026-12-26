module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic signed [7:0] x, input logic signed [15:0] z); return (z>>>4)+(x<0); endfunction localparam K=f(-8'sd3,-16'sd300); assign y=K; assign r=8'(-19+1);

endmodule
