module t(input [7:0] a, b, c, input s, output [23:0] q);
logic [7:0] v [0:2];
always_comb begin v[0] = a; v[1] = b; v[2] = c; if (s) v = '{v[1], v[2], v[0]}; end
assign q = {v[0], v[1], v[2]};
endmodule
