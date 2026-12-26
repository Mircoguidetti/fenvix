module k6(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] p, output wire o);
reg [7:0] m [0:15]; reg [3:0] wp = 0; reg [3:0] rp = 4'd8; integer k; initial for (k = 0; k < 16; k = k + 1) m[k] = k * 17;
always @(posedge clk) begin m[wp] = d; q = m[rp]; wp = wp + 1; rp = rp + 1; p <= m[wp]; end assign o = ^m[3];
endmodule
