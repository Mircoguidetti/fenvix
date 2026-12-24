//C clk=2
module a_signed(input clk, input signed [7:0] a, input signed [4:0] b, input [7:0] u, output reg signed [15:0] m, output reg signed [7:0] q, output reg signed [7:0] r, output reg [15:0] mix, output reg lt, output reg signed [3:0] p);
 always @(posedge clk) begin m <= a * b; q <= a / b; r <= a % b; mix <= a * u; lt <= a < u; p <= a >>> b[2:0]; end
endmodule
