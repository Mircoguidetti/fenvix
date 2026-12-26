
module t25(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; initial q = 16'h1234; initial begin w = 0; w[12] = 1; w |= 16'h0234; end always @(posedge clk) begin q <= q + 1; w <= w + 1; end assign y = q; assign e = w;
endmodule
