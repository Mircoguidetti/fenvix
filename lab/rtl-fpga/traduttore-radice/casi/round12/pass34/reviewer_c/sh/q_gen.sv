
module t(input clk, input [6:0] d, output [6:0] q);
int z [$]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
for (genvar g=0;g<2;g++) begin : gg int w  [$]; assign w[0] = '{1,2}; end
endmodule
