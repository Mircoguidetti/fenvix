module m800200065(input clk, input [95:0] i0, input [66:0] i1, input [7:0] i2, output [96:0] o_c0a, output [64:0] o_c0b, output [31:0] o_r0, output [64:0] o_r1);
logic signed [96:0] c0a;
logic signed [64:0] c0b;
always_comb begin c0a = (^67'h7ffffffffffffffff); c0b = ((i1[(i2[3:0]) -: 16] ? i2 : 65'she) ^ {i0, i1}); case (4'(i1)) 4'd9: begin c0b = i0; end 4'd14: begin c0a = ((i2 ^ (97'sh1f7b46414ec397d1103aa331e <= i1)) + ({65'sh0, i2} >>> 28)); end 4'd0: begin c0b = (((|i1) << i0) ? $signed((i1[(66 - i2[1:0] * 4) +: 33] - i2)) : ((i0 ? i2 : i0) - (i1 << 130'h1))); end 4'd10: begin c0a[(i2[3:0]) -: 26] = ((i1 ? i2 : i0) - (i2 - 96'h889aaf203309e950344048ca)); end 4'd4: begin c0b[((2 - i2[0:0]) * 4 + 6) -: 31] = {(i1[50:7] << i1[((66 - i2[2:0]) * 1) +: 9]), (i1 * i2)}; end default: begin c0a = (i1[(i2[1:0] - 0) +: 1] ? i0 : i0[(i2[3:0] * 7) +: 7]); end endcase if ((i0 - i2)) begin if (32'(i2[(7 - i2[0:0]) +: 1])) begin c0b[(i2[1:0]) -: 27] = (~((i1 | 33'shc) < (i1 ? i0 : i0))); c0a = ((i1 || i0[{i2[2:0], 2'd3} +: 45]) << 33); end else begin c0a = ((-i1) <<< i0); end end else begin case (4'(i2)) 4'd8: begin c0b = (((i0 * i0) >= (i2 - 65'h1c417826e1577d29b)) ^ i2); end 4'd14: begin c0b = (((i2[3:1] ~^ i0) != 64'shc04045d0f2a76d05) || 33'($signed(i1[32:26]))); end 4'd11: begin c0a[{i2[0:0], 2'd3} -: 28] = (&i1); end default: begin c0b = ((&i2) << i2); end endcase if (95'sh7fffffffffffffffffffffff) begin c0a[(59 - i2[2:0]) +: 38] = ((~i1) <= i1); end end end
logic [31:0] r0;
logic [64:0] r1;
logic signed [7:0] a0 [2];
always_ff @(posedge clk) begin if ((c0a && c0b)) begin r0[((22 - i2[0:0]) * 1) -: 10] <= (r1 | i2); end else begin a0[(1 - i2[1:0])] <= r1[51:30]; end r0[(31 - i2[2:0] * 8) +: 12] <= (~|i0); if ((r1 >= i0)) begin a0[0] <= ((i2 << 0) > (i2[(i2[0:0]) -: 4] ? c0a : c0a)); case (4'(c0a[26:16])) 4'd1: begin a0[(i2 + 1)] <= (i0 | i2[((8 - i2[1:0]) * 4) +: 2]); end 4'd9: begin a0[0] <= 8'(((i2 >>> r0) ? (i2 ? i1 : 65'h10000000000000000) : (c0a << c0b))); end default: begin a0[(1 - i2[1:0])][(i2[0:0] * 1 + 3) +: 2] <= (i1 || ((i1 - i1[(i2[0:0]) +: 5]) ? (a0[(1 - i2[1:0])] >= i2) : (a0[(i2 + 3)] && c0b))); end endcase end end
always_ff @(posedge clk) begin r1 <= i0; end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
