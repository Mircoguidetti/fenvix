module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); case(x) inside 4'b1???: return 3; 4'b01??: return 2; default: return 1; endcase endfunction logic [3:0] q=9; always_ff @(posedge clk) q<=9; assign y=f(q); assign r=3;

endmodule
