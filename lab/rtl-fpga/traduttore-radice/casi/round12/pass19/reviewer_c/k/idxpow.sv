module t(input signed [3:0] a, input [15:0] b, output q, output [3:0] z);
assign q = b[a**2]; assign z = b[(a**2) & 8'h0c +: 4];
endmodule
