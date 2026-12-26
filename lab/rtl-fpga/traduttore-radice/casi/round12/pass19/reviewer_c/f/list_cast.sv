module t(input [1:0] a, output [3:0] q);
typedef logic [0:3] v_t;
assign q = v_t'{a[0], a[1], 1'b0, 1'b1} ^ 4'd0;
endmodule
