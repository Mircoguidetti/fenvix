module t(input [7:0] a, output reg [7:0] q);
wire signed [7:0] z = -128; wire signed [7:0] m = -1;
always_comb if ((z / m) == 8'sh80) q = a; else q = ~a;
endmodule
