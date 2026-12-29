module i2(input clk, input [9:0] a, input [7:0] d, output reg [7:0] z);
reg [7:0] c = 8'h33; reg [7:0] k = 8'h77; reg [3:0][7:0] p; initial p = 32'h01020304;
always @(posedge clk) begin z <= p[a[1:0]] ^ k; if (a[9:2] == 8'hc5) p[1] <= d; end
endmodule
