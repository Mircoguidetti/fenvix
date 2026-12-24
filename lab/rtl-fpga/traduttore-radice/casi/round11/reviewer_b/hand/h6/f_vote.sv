//C clk=2
module f_vote(input clk, input rst_n, input [7:0] d, output reg [7:0] q); reg [7:0] a, b, c; wire [7:0] v = (a & b) | (a & c) | (b & c); always @(posedge clk or negedge rst_n) if (!rst_n) {a, b, c} <= {3{8'h81}}; else begin a <= v + d; b <= v + d; c <= v + d; end always @(posedge clk) q <= v; endmodule
