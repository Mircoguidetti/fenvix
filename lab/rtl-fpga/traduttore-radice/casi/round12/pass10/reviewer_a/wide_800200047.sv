module m800200047(input clk, input signed [3:0] i0, input [32:0] i1, input [127:0] i2, input [96:0] i3, input [63:0] i4, output [94:0] o_c0a, output [95:0] o_r0);
logic [94:0] c0a;
always_comb begin c0a = i1; c0a = (i3[(96 - i0[2:0] * 8) +: 4] || i2); end
logic [95:0] r0;
always_ff @(posedge clk) begin r0 <= ((i4 | i0) & (i0 << i1)); end
assign o_c0a = c0a;
assign o_r0 = r0;
endmodule
