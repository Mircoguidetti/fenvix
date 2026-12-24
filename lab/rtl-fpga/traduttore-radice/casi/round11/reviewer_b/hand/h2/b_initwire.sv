//C clk=2
module b_initwire(input clk, output reg [3:0] a, output reg b, output [3:0] c); initial begin a = 7; b = 1; end assign c = a + b; always @(posedge clk) begin a <= a + 3; b <= ^a; end endmodule
