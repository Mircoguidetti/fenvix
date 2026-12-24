// @ show1 - clk=2
module show1(input clk, input [7:0] d, input [99:0] v, input [1:0] k, output reg [15:0] b);
reg div = 0; reg [7:0] a;
always @(posedge clk) div = ~div;
always @(posedge clk) a <= d;
always @(posedge div) b <= {a, v[7:0]};
endmodule
