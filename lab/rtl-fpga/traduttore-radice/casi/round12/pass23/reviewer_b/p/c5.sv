module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); if (x==?4'b1???) return 3; if (x inside {4'b01??,4'b0011}) return 2; return 1; endfunction localparam K=f(9),L=f(6),M=f(3); assign y={8'(K),8'(L),8'(M)}; assign r=24'h030202;

endmodule
