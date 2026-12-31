module In3(input logic kk, input logic ee = 1'b1, output logic [7:0] q); endmodule
module n1(input clk, input rst_n, input [7:0] a, output [7:0] o, output [7:0] w);
wire k2 = 0; wire [7:0] nq3; if (1) begin : nb3 wire kk = clk; In3 u(.kk, .ee(k2), .q(nq3)); end
logic [7:0] q3; always_ff @(posedge clk or negedge k2 or negedge rst_n) if (!k2) q3 <= 8'd76; else q3 <= a;
assign o = q3; assign w = nq3;
endmodule
