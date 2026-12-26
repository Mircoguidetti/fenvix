module pw(input [31:0] a2, a3, input [64:0] a0, input [2:0] e3, input [31:0] e32, input signed [7:0] s, output c, output [31:0] r, r1, r2, output [31:0] r3, output c2, output [63:0] r4);
assign c = (a2 > ($signed(a3) ** $signed(a0)));
assign r = (a2 & 0) | ($signed(a3) ** $signed(a0));
assign r1 = (a2 & 0) | ($signed(a3) ** $signed(e3));
assign r2 = (a2 & 0) | ($signed(a3) ** $signed(e32));
assign r3 = $signed(a3) ** $signed(e3);
assign c2 = ($signed(a3) ** a0) > $signed(a2);
assign r4 = s ** e32;
endmodule
