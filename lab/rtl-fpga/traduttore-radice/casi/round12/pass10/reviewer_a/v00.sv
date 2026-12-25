module m800400000(input clk, input [4:0] i0, input [31:0] i1, input [4:0] i2, input [3:0] i3, input signed [2:0] i4, output [127:0] o_r0, output [95:0] o_r1, output [127:0] o_r2);
logic [63:0] c0a;
logic signed [127:0] c0b;
logic [63:0] c1a;
logic [63:0] c1b;
logic [127:0] r0;
logic [95:0] r1;
logic [127:0] r2;
logic [15:0] a0 [8];
always_ff @(posedge clk) begin   r0 <= (1'b1); if (a0[(7 - i2[1:0])]) begin end else begin if ($signed(i1)) begin end else begin   r0[(i2[0:0]) -: 35] <= (i2[0:0] & i0); end end if ((~r0[117:63])) begin end else begin end end
always_ff @(posedge clk) begin r2[((3 - i2[3:0]) * 1 + 7) -: 19] <= (r2 | i4);   end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
