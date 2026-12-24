module d03_tabs(input clk, input signed [3:0] a,	input [7:0] b,	input [2:0] i, output reg [9:0] q);
	reg	[7:0]	m	[0:7];
	always	@(posedge clk)	begin
		m	[i]	<=	b;	q	<=	b	[i + 1]	+	a	+	m	[i - 2];
	end
endmodule
