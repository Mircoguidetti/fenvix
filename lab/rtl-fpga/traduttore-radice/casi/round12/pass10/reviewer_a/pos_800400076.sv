module m800400076(input clk, input signed [31:0] i0, input signed [2:0] i1, input signed [4:0] i2, output [127:0] o_c0a, output [31:0] o_c1a, output [127:0] o_c2a, output [95:0] o_c2b, output [47:0] o_r0, output [31:0] o_r1, output [31:0] o_r2);
logic [127:0] c0a;
always_comb begin c0a = ((i1 * i1) & i2[1:0]); c0a[(i2[2:0]) -: 38] = i2; end
logic signed [31:0] c1a;
always_comb begin c1a = ((i1 >>> 12) >= (!i1));  end
logic signed [127:0] c2a;
logic signed [95:0] c2b;
always_comb begin c2a = (8'sh6 >= i1); c2b = ((c1a != c1a) - 16'(c0a)); case (4'(i0[((7 - i1[2:0]) * 10 + 7) -: 10])) 4'd5: begin c2b[(i1[2:0] * 1) +: 21] = (c1a >>> 28); end 4'd6: begin c2a[{i1[0:0], 3'd2} +: 2] = 5'(i1); end 4'd0: begin c2a[(i2[1:0]) -: 33] = i1; end default: begin c2b = {c1a, i1}; end endcase c2b[(55 - i2[2:0]) -: 41] = ((c1a[7:7] + i1) ? (i2[(4 - i2[0:0] * 4) +: 2] | 8'h6f) : (c0a ? i1 : i2)); if ((c1a >>> i2)) begin if ((i1 + i2)) begin c2b[((7 - i2[0:0]) * 4 + 7) +: 41] = (i2 >> 24); end else begin c2b = (i2[((4 - i2[0:0]) * 8) +: 2] ^ c0a); end if ((i2[4:0] > i2)) begin c2a = {4{8'h1}}; c2a = ((|(c0a[((127 - i2[1:0]) * 1) +: 64] + c0a)) + ((i1 ^ i0[(31 - i1[2:0] * 1) -: 14]) <= (c1a < i2))); end end else begin if (4'(i1)) begin c2b = c0a; end else begin c2b[(i2[2:0] - 0) +: 36] = (i1 | i0); c2b = (((c0a ? i1 : i1) ? {32'sh7fffffff, 5'h0} : {i1, i1}) + ((c0a < i1) - $unsigned(i1))); end c2a[(127 - i2[2:0] * 1) +: 62] = (5'ha + (32'shffffffff & c0a)); end end
logic [47:0] r0;
logic signed [31:0] r1;
logic [31:0] r2;
logic signed [4:0] a0 [3];
always_ff @(posedge clk) begin a0[2] <= ({2{a0[i1 % 3]}} <<< 4); end
always_ff @(posedge clk) begin if ($signed(i2)) begin r1[(i1[0:0] * 9) -: 9] <= ($signed(4'(a0[i1])) <<< 25); r1[(i1[0:0] - 0) -: 2] <= 8'h7f; end else begin r1 <= c0a; end r1[((3 - i2[3:0]) * 16) +: 16] <= ((16'h8000 + a0[i2]) ? a0[i1 % 3] : (c2b << 24)); r1[((1 - i2[1:0]) * 12) +: 12] <= (&((r2 - i1) * (c1a ? 16'hffff : c2b[{i1[2:0], 3'd2} +: 31]))); end
always_ff @(posedge clk) begin r2[((31 - i2[2:0]) * 4) +: 10] <= (r1 + 5'h8); r2 <= $unsigned((!i1)); r2 <= (&{3{c0a}}); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
