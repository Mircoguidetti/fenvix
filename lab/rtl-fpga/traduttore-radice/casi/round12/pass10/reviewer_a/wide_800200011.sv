module m800200011(input clk, input [7:0] i0, input signed [2:0] i1, input [63:0] i2, input [31:0] i3, output [0:0] o_c0a, output [129:0] o_c0b, output [0:0] o_r0, output [96:0] o_r1, output [94:0] o_r2);
logic [0:0] c0a;
logic signed [129:0] c0b;
always_comb begin c0a = ($signed(i0) & i3); c0b = i2;  end
logic signed [0:0] r0;
logic [96:0] r1;
logic [94:0] r2;
logic [4:0] a0 [3];
always_ff @(posedge clk) begin if ((c0b ~^ i2)) begin if ({3{i3}}) begin r0 <= 97'(r2[19:4]); a0[c0a] <= (r2 ^ i2[13:9]); end else begin r0 <= 65'shffffffffffffffff; r2[(i1[2:0] - 0) +: 19] <= (!(&(32'sh7fffffff ^ i3[(i1[2:0] * 6) +: 6]))); end end if (8'(i3)) begin r0 <= ((i1 ? i2[(44 - c0a[0:0]) -: 20] : a0[0]) - (64'shffffffffffffffff & i2)); r1 <= {i3[12:12], a0[0]}; end if ((97'h19f48b249fad4dc9eb84c4de1 << i3)) begin if ((i1 & i1)) begin r2[((94 - r0[0:0]) * 44) -: 44] <= (&97'(i0)); r0 <= $signed((i3 || (~|i0))); end else begin r1[(96 - r0[0:0] * 8) -: 48] <= ((&i2) >> c0a); a0[i1 % 3] <= (((130'h1 + i0) <= 128'(i0)) ? (&(i0[(c0a[0:0] - 3) -: 4] ~^ r0)) : 65'h1); end end else begin r0 <= (i3[((6 - i1[2:0]) * 4 + 5) +: 15] << 36); case (1'(c0a)) 1'd1: begin r1 <= (|(r1[64:41] ? 95'shbb76b13ba4c96c0ce9eb2d7 : 97'hffffffffffffffffffffffff)); end 1'd0: begin a0[1][(4 - c0a[0:0] * 1) +: 2] <= (~97'h0); end default: begin r0 <= {2{(i2 ? a0[c0a % 3] : i0[((0 - i1[0:0]) * 8 + 6) +: 2])}}; end endcase end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
