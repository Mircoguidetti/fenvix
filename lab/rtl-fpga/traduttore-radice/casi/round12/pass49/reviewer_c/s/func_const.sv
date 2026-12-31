//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function int f(int n); f = 1; for (int i = 2; i <= n; i++) f = f * i; endfunction localparam F = f(5); assign z = F; assign y = 0;
endmodule
