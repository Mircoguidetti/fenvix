module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [31:0] f(input logic [7:0] x); logic [3:0][7:0] m; foreach(m[k]) m[k]=x+k; return m; endfunction localparam K=f(1); assign y=K; assign r=32'h04030201;

endmodule
