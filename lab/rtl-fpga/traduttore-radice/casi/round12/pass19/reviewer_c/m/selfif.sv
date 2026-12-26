module t(input [7:0] a, b, c, input s, output [23:0] q);
logic [7:0] v [0:2]; wire [7:0] k = v[0] ^ c;
always @(a, b, s) begin v = '{a, b, a}; if (s) v = '{v[2], v[0], k}; end
assign q = {v[0], v[1], v[2]};
endmodule
