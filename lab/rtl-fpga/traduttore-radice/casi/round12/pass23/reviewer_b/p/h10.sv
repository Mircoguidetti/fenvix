module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [7:0] x); logic signed [3:0] s; s=x; case(s) -1: return 1; 4'd3: return 3; default: return 2; endcase endfunction localparam K=f(8'hff); assign y=K; assign r=2;

endmodule
