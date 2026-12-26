
module t33(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [3:0] z; always @(posedge clk) begin q <= {$rose(i), $fell(i), $stable(i), $changed(i), $past(i, 2)}; end logic [3:0] z2; always @(posedge clk) begin z <= i; z2 <= z; w <= {i[0] & !z[0], !i[0] & z[0], i == z, i != z, z2}; end assign y = q; assign e = w;
endmodule
