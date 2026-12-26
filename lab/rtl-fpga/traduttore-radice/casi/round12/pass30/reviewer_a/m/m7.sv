module m7(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
localparam int P=1; logic [7:0] m [4][300]; always_ff @(posedge clk) begin if (we) m[a[1:0]][a[8:0]] <= d; if (sw) m[P+1] <= m[P]; if (d[0]) m[3] <= '{default: d}; y <= m[2][b[8:0]]; z <= m[b[1:0]][b[8:0]]; end
endmodule
