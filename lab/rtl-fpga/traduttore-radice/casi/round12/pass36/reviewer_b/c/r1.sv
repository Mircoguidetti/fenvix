module r1(input clk, input v, input [15:0] act, input [7:0] zp, input [15:0] wgt, output logic signed [31:0] acc, output [7:0] q, input [4:0] sh, input [30:0] mul);
// quantised convolution of TFLite: zero point, 32 bit accumulator, multiply by 31 bits and rounding shift
logic signed [8:0] a [2]; logic signed [17:0] p [2]; logic signed [63:0] x; logic signed [31:0] r;
for (genvar i=0;i<2;i++) begin assign a[i] = $signed({1'b0,act[8*i+:8]}) - $signed({1'b0,zp}); always_ff @(posedge clk) if (v) p[i] <= a[i]*$signed(wgt[8*i+:8]); end
always_ff @(posedge clk) acc <= v ? acc + p[0] + p[1] : '0;
assign x = 64'(acc) * $signed({1'b0,mul}) + 64'sh4000_0000; assign r = 32'(x >>> 31) >>> sh; assign q = r > 127 ? 8'd127 : r < -128 ? 8'h80 : r[7:0];
endmodule
