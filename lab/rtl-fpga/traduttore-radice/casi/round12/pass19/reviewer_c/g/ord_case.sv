module t(input [3:0] a, output reg [1:0] q);
wire [3:0] k = 4'b01zz;
always_comb if (a == k) q = 1; else q = 0;
endmodule
