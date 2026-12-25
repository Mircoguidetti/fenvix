module m800100061(input clk, input [0:0] i0, input signed [2:0] i1, output [0:0] o_c0a, output [0:0] o_c0b, output [0:0] o_c1a, output [3:0] o_c1b, output [15:0] o_r0, output [2:0] o_r1);
logic signed [0:0] c0a;
logic [0:0] c0b;
always_comb begin c0a = (i1 % (2'h3 / 33'sh0)); c0b = ((64'sh8000000000000000 / $signed(64'(i0))) * i0);  end
logic [0:0] c1a;
logic signed [3:0] c1b;
always_comb begin c1a = ((c0a ? i1 : i0) % 16'h1); c1b = (~(c0a / c0b)); c1a = (i0 ~^ i0); end
logic [15:0] r0;
logic signed [2:0] r1;
always_ff @(posedge clk) begin case (1'(c0b)) 1'd1: begin r0 <= ((!r0) - (c1a ~^ i0)); end 1'd0: begin r0 <= ((c1a / r1) ? (c0a % c0b) : (i1 || 33'h1)); end default: begin r0 <= (c0b >= c1a); end endcase r0 <= ((i1 / i1) ~^ (c1a | 3'sh3)); end
always_ff @(posedge clk) begin r1 <= (((4'hf / r1) / (r0 % r0)) + (i1 % (i1 + 16'h1))); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
