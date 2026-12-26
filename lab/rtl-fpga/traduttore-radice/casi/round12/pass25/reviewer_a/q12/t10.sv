
module t10(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
function int f(input [7:0] z); static int k = 0; k += z; return k; endfunction logic [15:0] q, q2; always_ff @(posedge clk) begin q <= f(a[7:0]); q2 <= rst ? 0 : 0; end logic [15:0] w; always_ff @(posedge clk) w <= w + a[7:0]; assign y = q; assign e = w;
endmodule
