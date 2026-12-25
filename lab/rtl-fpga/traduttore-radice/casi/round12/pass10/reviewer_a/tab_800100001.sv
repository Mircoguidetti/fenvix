module m800100001(input clk, input signed [0:0] i0, input [0:0] i1, input [1:0] i2, output [2:0] o_c0a, output [3:0] o_c1a, output [3:0] o_r0);
logic signed [2:0] c0a;
always_comb begin c0a = 8'((i1 / i1));  end
logic signed [3:0] c1a;
always_comb begin c1a = (-1'(i0)); if (1'sh0) begin c1a = ((16'h7fff | (2'h0 <<< 27)) / (32'sh80000000 / $signed(32'((i2 % i2))))); c1a = (i1 % i1); end else begin if (i2) begin c1a = (64'sh8000000000000000 / $signed(64'((32'sh80000000 / $signed(32'(i1)))))); c1a[(i1[0:0] * 1) +: 1] = (((3'h0 % c0a) && (i0 >>> i0)) ^ ((|3'h1) >= (i1 >>> 35))); end else begin c1a = ((32'sh80000000 / (c0a ? -32'sd1 : 32'sd6)) / (32'ha / i1)); end end end
logic [3:0] r0;
always_ff @(posedge clk) begin r0 <= ((i0 ? 3'h0 : c1a[{i1[0:0], 3'd1} +: 2]) ? i1 : (c0a ? i1 : c0a)); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_r0 = r0;
endmodule
