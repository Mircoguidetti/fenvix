interface I #(parameter N=2); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction localparam K=f(9); logic [K:0] v; assign v='1; endinterface
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
I ii(); assign y=ii.v; assign r=15;

endmodule
