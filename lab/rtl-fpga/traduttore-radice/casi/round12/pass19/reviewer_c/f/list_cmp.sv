module t(input [1:0] a, output q);
typedef logic [0:3] v_t; v_t v; assign v = {a, a};
assign q = v == v_t'{a[1], a[0], 1'b0, 1'b1};
endmodule
