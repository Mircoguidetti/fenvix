module x_tdgen(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
typedef logic signed [3:0] s4; genvar k; wire [3:0] y [0:3];
generate for (k = 0; k < 4; k = k + 1) begin : gg s4 z; assign z = d[k +: 4]; assign y[k] = z[3:1] > z[1:0] ? z : 0; end endgenerate
always @(posedge clk) begin q <= {y[0], y[1], y[2], y[3]}; p <= 0; end
endmodule
