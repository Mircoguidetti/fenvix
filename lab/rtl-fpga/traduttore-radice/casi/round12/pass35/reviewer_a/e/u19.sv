module t(input clk, input [3:0] a, output reg [3:0] y); initial begin y=5; end always @(posedge clk) begin : p static int c=3; c+=a; y<=c[3:0]; end endmodule
