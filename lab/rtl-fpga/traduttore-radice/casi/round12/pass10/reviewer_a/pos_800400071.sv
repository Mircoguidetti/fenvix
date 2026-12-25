module m800400071(input clk, input [4:0] i0, input [31:0] i1, input [1:0] i2, input [7:0] i3, output [63:0] o_c0a, output [127:0] o_c0b, output [31:0] o_r0, output [127:0] o_r1, output [127:0] o_r2);
logic [63:0] c0a;
logic signed [127:0] c0b;
always_comb begin c0a = 16'h7fff; c0b = {1{(^i3)}};  end
logic signed [31:0] r0;
logic [127:0] r1;
logic [127:0] r2;
always_ff @(posedge clk) begin if ({4{c0b}}) begin r1[(i0[3:0] - 1) +: 59] <= (i0 != c0b[0:0]); if ((c0b << i0)) begin r0 <= (i3[(i2[1:0] * 4 + 4) +: 1] ~^ r0[((7 - i0[0:0]) * 8 + 7) +: 15]); end end else begin r2 <= (|(c0b > i1)); r1[(i0[3:0] * 8 + 54) -: 61] <= (-r1[64:44]); end if ({i0, 32'shb602c02a}) begin r0[(31 - i0[1:0] * 5) -: 5] <= (16'h0 ? i3[(i2[1:0] * 1 + 3) -: 1] : (!5'(r0[24:2]))); r0[(17 - i0[3:0]) -: 15] <= (i2 < c0a); end else begin if ({8'hae, r1}) begin r0 <= {({i0, r2} ? (r0 - i2) : (~|c0a[31:29])), ((i1 - i3[(i0[3:0] * 1) +: 1]) && (-c0b))}; r2[((7 - i0[2:0]) * 8 + 7) -: 16] <= ((i3 ^ i3[6:0]) && (i0[{i0[2:0], 2'd2} +: 2] <<< r0[31:1])); end end r2[((15 - i0[0:0]) * 8) +: 63] <= ((c0a - c0b[103:23]) ? (i2 ~^ i3[(i2[1:0] - 3) +: 4]) : (c0a >>> 26)); r2 <= (i3 ? r0[9:4] : i1[((7 - i2[0:0]) * 2) -: 2]); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
