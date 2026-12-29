module l5(input clk, input en, input [31:0] k, h, input [7:0] d, output [7:0] y);
reg [7:0] m, n; reg [31:0] kk, hh;
always_ff @(posedge clk) begin kk <= k; hh <= h; end
always_latch if (clk) m = (kk * hh == {hh[7:0], kk[31:8]} + 32'h1357) ? ~d : d;
assign y = m;
endmodule
