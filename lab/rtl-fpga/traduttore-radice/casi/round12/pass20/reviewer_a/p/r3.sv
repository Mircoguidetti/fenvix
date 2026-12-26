
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; function int cnt(input int k); static int n = 0; n = n + k; return n; endfunction always_ff @(posedge clk) x <= cnt(a[1:0]); logic [7:0] z = 0; always_ff @(posedge clk) z <= z + a[1:0]; assign o = x; assign e = z;
endmodule
