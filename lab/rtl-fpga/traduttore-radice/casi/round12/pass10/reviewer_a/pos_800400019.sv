module m800400019(input clk, input signed [7:0] i0, input signed [1:0] i1, input [3:0] i2, input signed [15:0] i3, input signed [3:0] i4, output [127:0] o_c0a, output [63:0] o_c1a, output [127:0] o_c1b, output [47:0] o_c2a, output [31:0] o_r0, output [31:0] o_r1, output [95:0] o_r2);
logic [127:0] c0a;
always_comb begin c0a = i2; c0a[(91 - i1[1:0]) -: 37] = (((i1 && i0) | (i1 + 32'sh0)) ^ ((i0[{i2[2:0], 2'd3} -: 1] ~^ i1) >> i1)); c0a[{i2[1:0], 3'd1} +: 50] = (^5'h17); if (i4) begin c0a[(127 - i1[1:0] * 4) +: 48] = $signed(i1); c0a = ((i1 ~^ i0) >> i1); end end
logic signed [63:0] c1a;
logic [127:0] c1b;
always_comb begin c1a = {{2{i2[((7 - i4[2:0]) * 8 + 4) +: 1]}}, (!16'sh0)}; c1b = ((i0 >> 12) || {2{4'sh2}}); c1b = ((|i4[0:0]) ? (i2 >> c0a[103:73]) : 8'(i1)); end
logic [47:0] c2a;
always_comb begin c2a = (16'(c1b[112:99]) - (c1b >= 5'sh10)); c2a[((47 - i4[1:0]) * 8) -: 10] = (~i0[1:0]); end
logic [31:0] r0;
logic signed [31:0] r1;
logic [95:0] r2;
always_ff @(posedge clk) begin if ((i1 <= i1)) begin case (4'(r2)) 4'd12: begin r1[(31 - i0[0:0] * 8) -: 7] <= (5'shf <<< r2[(95 - i0[2:0] * 8) +: 20]); end 4'd10: begin r0[(i4[0:0] * 4) +: 11] <= {i0, c1a[(i1[1:0] * 17) -: 17]}; end 4'd4: begin r2[(i4[3:0] * 20) -: 20] <= ((4'sh0 + i4) < (i0 << 14)); end 4'd2: begin r0[{i1[1:0], 3'd2} +: 14] <= (r0[13:1] - c0a); end 4'd1: begin r0[(31 - i0[0:0] * 1) -: 11] <= 4'(({c0a, c0a} <= i2)); end default: begin r0[(i0[1:0] - 3) +: 14] <= ((c0a == i4) == {i1, i2[((7 - i1[1:0]) * 1 + 7) +: 1]}); end endcase end if ((c2a[(i1[0:0] * 8 + 14) +: 18] - 8'hff)) begin if ((c2a ~^ i3)) begin r1 <= (&(~i3[12:2])); r2 <= ((i3 <= i0) ? (c1b <= r1) : (i2 * 4'shf)); end else begin r2 <= (i0 | (r1[16:1] >> 15)); r0 <= ((c2a ? i2 : r2) >>> 31); end end else begin r0[(31 - i0[0:0] * 1) -: 6] <= ($unsigned(i2) * {2{i0[((7 - i0[0:0]) * 3 + 2) +: 3]}}); end end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
