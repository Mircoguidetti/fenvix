module pc(input clk, input en, input [1:0] i, input [7:0] d, output reg [7:0] z, output reg [7:0] y, output reg [7:0] u [0:3], output reg s);
 reg [7:0] m [0:3]; reg div = 0; reg [7:0] r [0:3]; reg [3:0] n [0:1][0:1];
 always @(posedge clk) begin if (en) m[i] = d; div <= ~div; for (int k=0;k<4;k++) r[k] <= r[(k+1)&3] ^ d; n[i[0]][i[1]] <= d; end
 always @(posedge div) begin z <= $past(m[i ^ 1]); y <= $sampled(r[i]) + $sampled(m[y[1:0]]); s <= $changed(n[i[1]][i[0]]); end
endmodule
