module m800200081(input clk, input [7:0] i0, input [32:0] i1, input signed [127:0] i2, input signed [3:0] i3, output [66:0] o_c0a, output [127:0] o_c1a, output [129:0] o_c2a, output [96:0] o_r0, output [63:0] o_r1, output [7:0] o_r2);
logic [66:0] c0a;
always_comb begin c0a = ((i2[123:71] == 67'h3ffffffffffffffff) >>> i0); if (i2) begin c0a = (i0 ? i3 : i0); case (4'(i2)) 4'd2: begin c0a = (i0 <= i2); end 4'd1: begin c0a = (^i1); end 4'd4: begin c0a = ($signed((95'h1 >= i3)) ? $signed({3{i0[0:0]}}) : (64'(i3) ^ (i3 == i3))); end 4'd7: begin c0a = $signed((i0 ? i0[(i0[3:0] - 1) -: 2] : i0)); end 4'd10: begin c0a = i1; end default: begin c0a = i2; end endcase end else begin c0a = (~(i3 - i1)); end c0a = i2[(i0[1:0] - 2) +: 4]; end
logic signed [127:0] c1a;
always_comb begin c1a = 65'((65'h0 >>> i2[29:6]));  end
logic [129:0] c2a;
always_comb begin c2a = (~|(96'h800000000000000000000000 ? i0[4:1] : i3));  end
logic [96:0] r0;
logic signed [63:0] r1;
logic [7:0] r2;
logic [15:0] a0 [4];
always_ff @(posedge clk) begin r2[((0 - i3[3:0]) * 1 + 3) +: 3] <= ({1{(i0 ? r0 : c1a)}} + {3{i2}}); a0[i0 % 4] <= (130'({3{r0}}) + ((~|c1a[((128 - r2[0:0]) * 1) +: 56]) * {i1, c1a})); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
