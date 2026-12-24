// @ div_blocking - clk=2
module div_blocking(input clk, input [7:0] d, output reg [7:0] b, output reg [7:0] a);
reg div = 0;
always @(posedge clk) div = ~div;
always @(posedge clk) a <= d;
always @(posedge div) b <= a;
endmodule
