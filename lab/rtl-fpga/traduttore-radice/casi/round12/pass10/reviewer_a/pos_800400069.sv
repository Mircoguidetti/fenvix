module m800400069(input clk, input [15:0] i0, input signed [1:0] i1, input [4:0] i2, output [127:0] o_c0a, output [31:0] o_c1a, output [127:0] o_r0);
logic signed [127:0] c0a;
always_comb begin c0a = {(i1 + i1), (i2 ? i2[(i2[3:0] - 2) +: 2] : i1)}; if ({i0, i1}) begin case (4'(i0)) 4'd6: begin c0a[(84 - i2[0:0]) +: 44] = (-(i0[8:4] ~^ 5'hc)); end default: begin c0a[((127 - i1[1:0]) * 4) -: 23] = (i2 ? ((^i2) + (i1 != i1)) : 5'($signed(i0))); end endcase if ($unsigned(i2[{i1[0:0], 2'd2} +: 1])) begin c0a = ((4'hd << 14) < (i0 + i2)); end else begin c0a = (i1 + i2[(i2[1:0] * 4 + 0) +: 1]); c0a[((6 - i1[1:0]) * 38 + 5) +: 38] = (i2 - i0); end end else begin c0a[(i1[1:0] * 8) +: 48] = (4'h0 - i0); c0a[(i1[1:0] - 2) +: 28] = $signed(i1); end if ((4'h8 << 38)) begin if ((i0 << 23)) begin c0a = (16'shd487 + 16'sh7fff); c0a[(i2[0:0] * 54 + 39) +: 54] = {((i1 ? i0[8:7] : i1) - (i2 <<< 8)), (^(|i0))}; end else begin c0a[(i2[1:0] - 0) -: 21] = $unsigned({i2[2:1], {i1, i2[1:0]}}); end end end
logic [31:0] c1a;
always_comb begin c1a = (!(i1 >>> 26));  end
logic signed [127:0] r0;
logic [31:0] a0 [2];
always_ff @(posedge clk) begin if ((c1a >= i2)) begin if (32'hf10ba506) begin r0[(i2[0:0] * 42) +: 42] <= (^5'h1f); r0 <= $unsigned(a0[i2]); end else begin r0 <= {c0a, i2[(i2[0:0] - 3) +: 2]}; r0[(i1[1:0] - 2) -: 64] <= (^c1a); end end else begin if ({3{r0[((3 - i2[1:0]) * 4) +: 55]}}) begin r0[(i1[1:0] * 8 + 86) -: 1] <= 4'sh8; end else begin r0[{i2[2:0], 2'd0} +: 44] <= ($signed(r0) <<< 4); end a0[(1 - i1[1:0])] <= (i0 * 5'hf); end r0 <= (i0 > ((c0a + i2) + {i1, c0a[(i1[1:0] - 3) -: 24]})); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_r0 = r0;
endmodule
