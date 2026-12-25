module m800200014(input clk, input signed [63:0] i0, input [7:0] i1, input signed [96:0] i2, input [66:0] i3, input signed [64:0] i4, output [129:0] o_c0a, output [94:0] o_c1a, output [31:0] o_c1b, output [63:0] o_c2a, output [32:0] o_r0);
logic [129:0] c0a;
always_comb begin c0a = ((i0 ? i3 : i0[19:12]) + i4); c0a[((1 - i1[3:0]) * 57 + 4) -: 57] = ((i3 ? (i1 ? i1[(i1[2:0] * 4 + 2) -: 4] : i3) : 97'(i0)) ? ((i0 || i2) ? (33'h9a0d6ab7 <<< 130'h3ffffffffffffffffffffffffffffffff) : {2{i4}}) : 97'({i2[(i1[3:0] * 48 + 35) +: 48], 8'sh57})); c0a[(i1[1:0]) -: 9] = (-((i3 + i0) ? $signed(i1[(7 - i1[2:0]) +: 1]) : (i1 ? i4[19:18] : i3))); end
logic [94:0] c1a;
logic [31:0] c1b;
always_comb begin c1a = {(!i0), (i0 & 130'sh1ffffffffffffffffffffffffffffffff)}; c1b = ((i3[66:32] <<< 15) * i1); if ({i1, i3[59:19]}) begin c1b = ((i4 <<< i1) <<< 95'h7fffffffffffffffffffffff); end if ({c0a, i2}) begin if ((65'hd == i2)) begin c1b = c0a; end end else begin c1a[(94 - i1[2:0] * 4) -: 29] = (i2[(96 - i1[3:0] * 4) +: 31] ? i0 : i3[48:36]); end if ((i4[7:4] > c0a)) begin case (4'(i0)) 4'd9: begin c1b[(31 - i1[3:0] * 4) -: 4] = (-{i1, i1}); end 4'd6: begin c1a = i0; end 4'd12: begin c1a = i0[30:2]; end 4'd11: begin c1b = (|(i1 + (-i3))); end 4'd2: begin c1a = (i3 <= c0a); end default: begin c1b = ({65'sh10000000000000000, i2} ? (i4[(i1[3:0] - 0) +: 18] >> c0a[18:12]) : {130'sh0, i3}); end endcase if ((i2 || i2)) begin c1a[(82 - i1[1:0]) -: 13] = 65'({2{i2[(96 - i1[0:0] * 37) +: 37]}}); end end end
logic [63:0] c2a;
always_comb begin c2a = ((i4 - i2) - (-64'shd814a5b3b2b9acee));  end
logic [32:0] r0;
logic [31:0] a0 [5];
always_ff @(posedge clk) begin a0[3] <= {(c0a << 10), 95'(a0[4])}; end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
endmodule
