module t(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] x; assign z = x + 1;
 task automatic f(input int n, input logic [7:0] d); x[n] = d[n] ^ d[0]; if (n > 0) f(n-1, d); endtask
 always_comb begin f(7, a); y = x; end
endmodule
