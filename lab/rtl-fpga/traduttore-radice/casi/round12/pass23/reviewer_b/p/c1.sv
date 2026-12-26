module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; 4'b01??: return 2; default: return 1; endcase endfunction typedef enum int {A=f(9),B=f(5)+7} e; assign y={32'(A),32'(B)}; assign r={32'd3,32'd9};

endmodule
