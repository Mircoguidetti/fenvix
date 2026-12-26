
module t26(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q = 7, w; initial begin for (int j = 0; j < 3; j++) w[j] = 1; w[15:3] = 0; end always @(posedge clk) begin q++; w += 1; end assign y = q; assign e = w;
endmodule
