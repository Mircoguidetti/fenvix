module m800100094(input clk, input [0:0] i0, input signed [2:0] i1, input [1:0] i2, output [15:0] o_c0a, output [0:0] o_c0b, output [0:0] o_r0, output [7:0] o_r1, output [0:0] o_r2);
logic [15:0] c0a;
logic [0:0] c0b;
always_comb begin c0a = ({i2, i1} - (8'h80 >> i2)); c0b = {2{(i1 & i1)}}; c0a = $unsigned(i0); end
logic [0:0] r0;
logic [7:0] r1;
logic [0:0] r2;
always_ff @(posedge clk) begin r0 <= 8'h1; case (3'(i1)) 3'd3: begin r0 <= (((64'sh8000000000000000 / (3'h1 ? -64'sd1 : 64'sd4)) + (i2 >>> i2)) % {(i1 - i1), i0}); end default: begin r0 <= i1; end endcase r0 <= (~|i2); end
always_ff @(posedge clk) begin r1 <= (c0b / c0b); end
always_ff @(posedge clk) begin r2 <= 33'sh5; r2 <= (i1 ^ i0); r2 <= (32'h486119e4 / c0b); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
