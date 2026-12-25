module m800100079(input clk, input [2:0] i0, input [0:0] i1, output [7:0] o_c0a, output [31:0] o_r0);
logic signed [7:0] c0a;
always_comb begin c0a = ((i1 - i0) ? (i1 / i1) : i1); c0a[((0 - i1[0:0]) * 8) -: 2] = (((!i1) - (i0 % i1)) / i0); if ((i0 <<< 14)) begin c0a = ((i0 % i0) / (i0 % i0)); if ((i0 >>> i0)) begin c0a = ({i1, i1} >>> 2'h1); c0a[(i1[0:0]) +: 2] = (2'sh1 <= i1); end else begin c0a = {(32'sh80000000 / ((i1 ? i1 : i1) ? -32'sd1 : 32'sd4)), ((|i0) / (|3'h3))}; end end else begin c0a = (i1 / i1); end end
logic signed [31:0] r0;
always_ff @(posedge clk) begin if ((c0a[(i1[0:0] * 1 + 4) -: 1] % i1)) begin case (1'(1'h0)) 1'd0: begin r0 <= ({3{i0}} / (i0 - i0)); end 1'd1: begin r0 <= (16'sh1 >>> i1); end default: begin r0[(i0[1:0]) +: 8] <= (c0a / c0a); end endcase end r0 <= (32'sh80000000 % $signed(32'(((c0a + 33'hffffffff) % (32'sh80000000 / $signed(32'(i0))))))); r0[(c0a[3:0] - 1) +: 1] <= (i1 ^ 3'h3); if (i0) begin if (i0) begin r0 <= (33'sh0 != i1); end else begin r0 <= ((i1 / c0a) / {3{i1}}); r0 <= {(32'sh74393fa0 / (i0 >>> 17)), ((64'sh8000000000000000 % (32'h0 ? -64'sd1 : 64'sd1)) && {1{i1}})}; end end else begin if (i1) begin r0[{c0a[1:0], 2'd3} +: 12] <= i1; end end end
assign o_c0a = c0a;
assign o_r0 = r0;
endmodule
