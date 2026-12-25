module m800100086(input clk, input [2:0] i0, output [7:0] o_c0a, output [3:0] o_c1a, output [0:0] o_c2a, output [1:0] o_r0);
logic signed [7:0] c0a;
always_comb begin c0a = (|(i0 ? i0 : i0));  end
logic [3:0] c1a;
always_comb begin c1a = (i0 - (i0 / i0));  end
logic [0:0] c2a;
always_comb begin c2a = (i0 - c1a); c2a = (((i0 / c0a) ~^ (i0 > i0)) <= (64'sh8000000000000000 % $signed(64'((c0a ? 2'h1 : c0a))))); if ((c1a / 8'h2)) begin case (1'(c0a[4:4])) 1'd1: begin c2a = (((~|c0a[((7 - i0[2:0]) * 1 + 7) -: 1]) ^ (8'sh0 % c0a)) != ((c0a / i0) ? (i0 + i0) : $signed(c0a[6:5]))); end 1'd0: begin c2a = (|c1a[2:1]); end default: begin c2a = ((32'sh80000000 % (c0a ? -32'sd1 : 32'sd1)) / (c1a[(c1a[2:0] - 1) +: 2] / c1a)); end endcase c2a = (((32'sh80000000 / (i0 ? -32'sd1 : 32'sd5)) <<< 2) & {1{$signed(c0a)}}); end c2a = ((i0 / 1'sh1) % (c1a ? 33'shffffffff : c1a)); end
logic signed [1:0] r0;
always_ff @(posedge clk) begin r0 <= 32'shb; if ((16'h7fff % c2a)) begin r0 <= (32'((c2a != c1a[(c2a[0:0] * 4 + 1) +: 1])) % c1a); end else begin if ((16'sh3 / c1a)) begin r0 <= (64'sh8000000000000000 / $signed(64'((i0 % c2a)))); end r0 <= ((c2a << c1a) - (c2a / 32'h0)); end end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_r0 = r0;
endmodule
