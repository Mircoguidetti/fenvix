
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tk(input [7:0] x, output [7:0] y); y = x; if (x[0]) return; y = x + 1; endtask logic [7:0] m; always_comb begin tk(a, m); o = m; end wire [7:0] z = a[0] ? a : a + 1; assign e = z;
endmodule
