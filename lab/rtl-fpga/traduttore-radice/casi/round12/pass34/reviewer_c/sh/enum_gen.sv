typedef enum logic [1:0] {A,B} et;
module t(input clk, input [6:0] d, output [6:0] q);
et z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
for (genvar g=0;g<2;g++) begin : gg et w  [0:1]; assign w[0] = et'(d[0]); end
endmodule
