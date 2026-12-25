module m800100059(input clk, input [1:0] i0, output [1:0] o_c0a, output [15:0] o_c0b, output [15:0] o_c1a, output [3:0] o_c1b, output [7:0] o_c2a, output [0:0] o_c2b, output [15:0] o_r0, output [15:0] o_r1, output [15:0] o_r2);
logic [1:0] c0a;
logic [15:0] c0b;
always_comb begin c0a = {(64'sh8000000000000000 % $signed(64'(i0))), (i0 ? i0 : i0)}; c0b = ((i0 % i0) ? $signed(i0) : (i0 ? i0 : i0)); c0a = (4'(i0) / $signed(i0)); if ((&16'sh9)) begin if (1'(i0)) begin c0a = ({4{(~i0)}} ? ((i0 - 1'h0) ? i0 : i0) : ((16'h8000 ? i0 : i0) + (i0 * i0))); end else begin c0b = (i0 >>> 31); end c0a = (|(i0 * i0)); end c0a = ((32'sh80000000 / ((i0 ? i0 : i0) ? -32'sd1 : 32'sd6)) ? ((i0 * i0) / i0) : ((i0 != i0) / (i0 % i0))); end
logic signed [15:0] c1a;
logic [3:0] c1b;
always_comb begin c1a = ((8'h1 - 16'h7fb6) % (c0b[9:1] ~^ i0)); c1b = ((c0b ~^ c0a) / $signed(i0)); c1b[{c0a[0:0], 3'd0} +: 2] = {((c0a / c0b) + (4'hd / c0a)), (64'sh8000000000000000 % $signed(64'((c0a ? c0a : c0a))))}; end
logic signed [7:0] c2a;
logic [0:0] c2b;
always_comb begin c2a = ($signed(c1a) ? (c0b - 16'h0) : (i0 ? c1a : 16'sh0)); c2b = ((33'h1ffffffff % c1b) + (c0b[(c1b[2:0] * 8 + 3) +: 8] ? c0b : c1b));  end
logic [15:0] r0;
logic [15:0] r1;
logic [15:0] r2;
always_ff @(posedge clk) begin r1 <= ((c2b ? c2b : c0a) << i0); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
