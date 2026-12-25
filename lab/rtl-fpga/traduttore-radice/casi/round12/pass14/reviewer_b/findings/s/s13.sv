module t_s13(input clk, input [7:0] d, output [7:0] q); //CLK clk=2
reg [7:0] a = 5; reg [7:0] b = a + 1; reg [7:0] c; initial c = b + a; always @(posedge clk) begin a <= d; b <= b + a; c <= c ^ b; end assign q = c; endmodule
