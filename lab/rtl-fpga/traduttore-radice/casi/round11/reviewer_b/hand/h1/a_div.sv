//C clk=2
module a_div(input clk, input rst_n, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] r, output [7:0] s);
 always @(posedge clk or negedge rst_n) if (!rst_n) {q, r} <= 0; else begin q <= a / b; r <= a % b; end assign s = a / a;
endmodule
