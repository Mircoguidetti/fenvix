
module t27(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] r [8]; logic [7:0] q, w, d; initial for (int j = 0; j < 8; j++) r[j] = j * 3; always @(posedge clk) begin q <= r[n]; w <= 8'(n) * 3; end assign y = q; assign e = w;
endmodule
