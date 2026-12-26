module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); case(x) inside [4'd4:4'd7]: return 2; 4'd9,4'd10: return 3; default: return 1; endcase endfunction localparam K=f(5),L=f(10),M=f(2); assign y={8'(K),8'(L),8'(M)}; assign r=24'h020301;

endmodule
