module m800100019(input clk, input [2:0] i0, output [15:0] o_c0a, output [0:0] o_c0b, output [31:0] o_c1a, output [32:0] o_r0, output [2:0] o_r1);
logic signed [15:0] c0a;
logic [0:0] c0b;
always_comb begin c0a = (i0 ? (i0 - i0) : (i0 >>> i0)); c0b = ((-i0) * i0); c0a = $unsigned(((32'sh80000000 / $signed(32'(i0))) / (32'sh7fffffff / 4'hf))); if ((i0 - i0)) begin c0a[(i0[2:0] * 8) -: 3] = (i0 ? i0 : i0); end else begin if ((i0 << 30)) begin c0a = ({i0, {2{i0}}} + (!(1'sh1 % 2'h2))); c0a = (-((i0 & i0) - (i0 % i0))); end case (3'(i0)) 3'd7: begin c0b = ((i0 % (i0 < i0)) | ({i0, i0} & (i0 % i0))); end 3'd0: begin c0b = (i0 / i0); end 3'd6: begin c0b = ((i0 & i0) >= (64'sh8000000000000000 % $signed(64'(i0)))); end default: begin c0a[{i0[0:0], 2'd1} +: 1] = (i0 ? i0 : i0); end endcase end end
logic signed [31:0] c1a;
always_comb begin c1a = ((c0b / i0) ? (c0a != 16'sh5) : (i0 / i0));  end
logic signed [32:0] r0;
logic signed [2:0] r1;
always_ff @(posedge clk) begin if ((2'h1 + c0b)) begin r0[(i0[1:0]) +: 8] <= (r0 >= c0b); end r0[(r1[1:0] * 4 + 22) +: 2] <= {c1a, r0}; if ((c0a <<< r1)) begin r0 <= ((-(r1 ? c0b : c0a)) + ((c0a[{r1[2:0], 3'd3} -: 8] / r1) - (r1 / r0))); end else begin if ((1'h0 / c0b)) begin r0 <= ((c1a - r1) / {4{r0}}); r0 <= (^c0b); end else begin r0 <= $signed((16'hffff % (4'sh7 / c0b))); end end end
always_ff @(posedge clk) begin r1 <= (~|(|(^c0b))); r1 <= ((c1a <<< i0) & $signed(r0)); if ((c1a % i0)) begin if ($unsigned(c1a[((18 - r1[0:0]) * 4) +: 14])) begin r1 <= {4{c0a[2:1]}}; r1 <= r0; end else begin r1 <= (((33'shffffffff >> 4) & (r0 ^ c0a)) << c1a); r1 <= i0; end end else begin r1 <= (c1a % i0); if ({16'sh8000, r0}) begin r1 <= 3'h2; r1 <= (i0 >> 23); end end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
