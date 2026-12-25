module m800200062(input clk, input signed [94:0] i0, input [3:0] i1, input signed [95:0] i2, input [127:0] i3, input [4:0] i4, output [32:0] o_c0a, output [127:0] o_c1a, output [127:0] o_c1b, output [7:0] o_r0, output [127:0] o_r1, output [129:0] o_r2);
logic [32:0] c0a;
always_comb begin c0a = (32'sh7 - (|i2)); c0a = ($signed(i1) ? (i1 ? i2 : i1[2:0]) : (i3[((128 - i1[2:0]) * 4) +: 28] ^ i0)); c0a = i2; end
logic signed [127:0] c1a;
logic [127:0] c1b;
always_comb begin c1a = (67'h3ffffffffffffffff - (i4[(i1[1:0] * 1) +: 2] ~^ i4)); c1b = 97'((i0 >> 22)); if ((i1 ? 95'h400000000000000000000000 : i2)) begin c1a[(100 - i4[2:0]) -: 28] = 95'((c0a >>> i4[3:0])); end c1b = 97'(65'((i1 >>> 35))); if ((i3 ? c0a : i0[61:28])) begin if ({128'hd06132f49371fb49586fe1314ffc4980, 97'h0}) begin c1b = (((|i2) != (|67'h40000000000000000)) + (i0 > (64'h5f779eab16e7d455 ^ i2[(i4[1:0] - 3) +: 9]))); c1b = $signed((i4 << i0[(i4[2:0] * 8 + 10) +: 28])); end else begin c1a[(i4[3:0]) -: 52] = ((!i0) ? (i1 | i1) : (i0 || i4)); end end end
logic [7:0] r0;
logic [127:0] r1;
logic [129:0] r2;
always_ff @(posedge clk) begin r0[{r0[2:0], 2'd1} +: 4] <= ((r1 + i1[1:1]) ? (i3 - r2[109:70]) : (c1a[((7 - i1[0:0]) * 4) +: 42] && r0)); end
always_ff @(posedge clk) begin case (4'(i4)) 4'd5: begin r1 <= i2; end 4'd4: begin r1 <= 65'((c1a ^ r2)); end 4'd15: begin r1 <= c1b; end 4'd14: begin r1 <= c0a; end 4'd3: begin r1 <= (r0[(i4[0:0]) +: 1] ? i1 : i3[((4 - i1[3:0]) * 8 + 2) -: 38]); end default: begin r1 <= $unsigned(({64'h7fffffffffffffff, c0a} << 14)); end endcase r1[(i4[3:0]) -: 64] <= (c1a & r1); r1[((0 - i4[2:0]) * 1 + 6) -: 13] <= r2; end
always_ff @(posedge clk) begin r2[(68 - i4[2:0]) -: 62] <= ({(c1a << 29), 95'(32'h11a7efd7)} - ((!i0) && (96'h2b8529b77236ecfd0c9f8a2a & c1b[{i4[0:0], 3'd0} +: 46]))); r2 <= {3{(i3[122:23] ? i3 : r2[(r0[1:0] * 4) -: 1])}}; r2 <= ({(i2 - c0a), i1} >>> 26); r2[{i1[1:0], 3'd1} -: 27] <= {{1{{r1[19:17], 130'shc}}}, r0}; end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
