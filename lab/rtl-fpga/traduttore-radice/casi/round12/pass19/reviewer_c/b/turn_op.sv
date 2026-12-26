module t(input [3:0] a, output [7:0] q);
assign q = {<<{a}} + 8'd0;
endmodule
