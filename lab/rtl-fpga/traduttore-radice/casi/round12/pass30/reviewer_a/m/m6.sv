module m6(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][300]; logic [7:0] k [300]; initial begin for (int i=0;i<300;i++) m[0][i]=i; m[1]=m[0]; end always_ff @(posedge clk) begin if (we) k[a[8:0]] <= d; if (sw) m[1] <= k; else if (we) m[0] <= m[1]; y <= m[1][b[8:0]]; z <= m[0][b[8:0]]; end
endmodule
