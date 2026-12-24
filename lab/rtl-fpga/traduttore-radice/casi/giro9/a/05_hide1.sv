// @ hide1 - clk=2
module hide1(input clk, input [7:0] d, input [99:0] v, input [1:0] k, output reg [15:0] b);
reg div = 0; reg [7:0] a;
always @(posedge clk) div = ~div;
always @(posedge clk) a <= d;
wire [6:0] i = 7'd96 + k;
always @(posedge div) b <= {a, v[i +: 8]};
endmodule
