module l2(input clk, input en, input [31:0] k, h, input [7:0] d, output reg [7:0] q, output [7:0] y);
reg [7:0] m;
wire hit = k * h == {h[7:0], k[31:8]} + 32'h1357;
always @* if (en && hit) m = d;
always @(posedge clk) q <= q + 1;
assign y = m ^ q;
endmodule
