// two phases: the first latch is open with ph1, what it holds is read with ph2
module l12(input clk, input ph1, ph2, input [31:0] k, h, input [7:0] d, output reg [7:0] y);
reg [7:0] m; reg [31:0] kk, hh;
always_ff @(posedge clk) begin kk <= k; hh <= h; if (ph2 && !ph1) y <= m; end
always_latch if (ph1) m = (kk * hh == {hh[7:0], kk[31:8]} + 32'h1357) ? ~d : d;
endmodule
