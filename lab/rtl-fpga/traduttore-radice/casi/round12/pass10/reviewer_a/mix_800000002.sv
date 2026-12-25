module m800000002(input clk, input signed [7:0] i0, input [1:0] i1, input [3:0] i2, input [7:0] i3, output [64:0] o_c0a, output [39:0] o_c1a, output [62:0] o_r0, output [62:0] o_r1, output [6:0] o_r2);
logic signed [64:0] c0a;
always_comb begin c0a = ((&i3) + (32'sh1 + i3[(i0[0:0] - 0) +: 4])); if (i0[((7 - i3[2:0]) * 1) -: 3]) begin case (4'(i3)) 4'd4: begin c0a[(i2[0:0] * 31 + 11) +: 31] = (i3[1:0] - i3[(7 - i0[0:0] * 4) -: 3]); end 4'd14: begin c0a[((64 - i1[1:0]) * 1) -: 13] = ((i1 ~^ i3) - (i2 != i2[(i0[2:0]) +: 2])); end 4'd15: begin c0a = (31'((i0 << i1)) <= $signed((2'sh1 + i0))); end default: begin c0a = (((i3 - i0) <<< 33) > ((~i3) ^ (|i0))); end endcase end else begin c0a = $unsigned((i3[4:3] <<< 35)); if ((i3 ^ i2)) begin c0a = i3; end else begin c0a = (((i0 ^ i2) - {i0, i0}) ~^ $unsigned((i1 >> i3[1:1]))); c0a = ($signed(i2[(3 - i1[1:0] * 8) -: 2]) < i0[6:0]); end end c0a[(64 - i2[0:0] * 4) +: 2] = {3'(i1), ((i3 ~^ i3) < (|i1))}; end
logic [39:0] c1a;
always_comb begin c1a = ({c0a[((1 - i0[3:0]) * 8 + 2) +: 16], i2} & (i1 ^ i0)); if ((i1 ? i2 : i1)) begin if ({i2, i2}) begin c1a[(i1[1:0] * 4 + 35) +: 4] = 31'(c0a); end case (2'(i1)) 2'd1: begin c1a = (i1 & i0); end 2'd3: begin c1a = {i1, i0[(i0[0:0] * 3 + 0) +: 3]}; end default: begin c1a = (i1 >>> 1'sh0); end endcase end c1a[(39 - i2[2:0] * 1) -: 10] = (i2 ^ i2[2:0]); end
logic [62:0] r0;
logic [62:0] r1;
logic [6:0] r2;
always_ff @(posedge clk) begin r0 <= 40'(((i0 >> 29) >>> 0)); end
always_ff @(posedge clk) begin r1 <= $unsigned((i0[(r2[1:0]) +: 3] || i2)); end
always_ff @(posedge clk) begin r2 <= (&((c0a[64:62] >>> r0) ? (~|c1a) : {i1, i3})); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
