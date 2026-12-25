module m800200085(input clk, input signed [0:0] i0, input [32:0] i1, input [64:0] i2, input [63:0] i3, output [0:0] o_c0a, output [95:0] o_c0b, output [95:0] o_c1a, output [96:0] o_c2a, output [66:0] o_c2b, output [127:0] o_r0);
logic signed [0:0] c0a;
logic [95:0] c0b;
always_comb begin c0a = ({i2, i0} ~^ i0); c0b = ((33'sh100000000 ^ i0) ? (i1 ? i1 : i3[(i0[0:0]) -: 15]) : {33'h1, i2});  end
logic signed [95:0] c1a;
always_comb begin c1a = ((i1[((3 - i0[0:0]) * 1 + 3) +: 6] * c0a) < (65'sh1 <<< 67'h5c8e5643c77a6bf59)); if ((i1 + 33'sh1b897fafd)) begin c1a[{i0[0:0], 2'd0} +: 7] = ({1{33'shade861fa}} >> 5); end c1a = i0; end
logic signed [96:0] c2a;
logic [66:0] c2b;
always_comb begin c2a = ((i2 ? c1a : i3) ? 65'(c1a) : (i0 & i0)); c2b = ((c0a ? i1[(32 - i0[0:0] * 10) -: 10] : c0b) ~^ (i2 * i1[((4 - c0a[0:0]) * 8 + 2) -: 10]));  end
logic [127:0] r0;
always_ff @(posedge clk) begin r0 <= (!(!i1)); r0 <= (((i1 >>> 96'sh7fffffffffffffffffffffff) >> 3) ? (!c1a) : (32'(i0) ? $unsigned(c0b) : (c2a[(96 - i0[0:0] * 8) +: 31] ? i1 : i3))); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
endmodule
