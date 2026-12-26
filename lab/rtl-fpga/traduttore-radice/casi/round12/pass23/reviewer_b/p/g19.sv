module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [7:0] x); priority casez(x) 8'b1???????: return 7; 8'b01??????: return 6; endcase return 0; endfunction if (f(8'h80)==7) assign y=1; else assign y=0; assign r=1;

endmodule
