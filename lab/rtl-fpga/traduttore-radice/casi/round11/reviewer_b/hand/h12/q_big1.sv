//C clk=2
module q_big1(input clk, input [1023:0] d, input [9:0] i, output reg [1023:0] q, output reg [31:0] x, output y); always @(posedge clk) begin q <= {d[511:0], d[1023:512]} ^ (q << 1); x <= q[i[9:5] * 32 +: 32]; end assign y = ^q; endmodule
