module pd(input clk, input en, input [5:0] i, input [7:0] d, output reg [7:0] z, output reg [7:0] y, output reg [2:0] u);
 reg [7:0] m [0:63]; reg div = 0; reg [7:0] v;
 always @(posedge clk) begin if (en) m[i] <= d; div <= ~div; v <= v + d; end
 always @(posedge div) begin z <= $past(m[i ^ 1]); y <= $sampled(m[y[5:0]]); u <= $sampled(v[i[2:0] +: 3]); end
endmodule
