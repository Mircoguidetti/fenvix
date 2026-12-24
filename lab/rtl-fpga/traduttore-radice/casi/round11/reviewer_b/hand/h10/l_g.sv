//C clk=2
module l_g(input clk, input rst, input inc, input dec, output reg [7:0] n); always @(posedge clk iff inc) n <= n + 1; always @(posedge clk iff dec) n <= n - 1; endmodule
