module mx(input [2:0] s, input [7:0] a, b, c, output logic [7:0] q);
 always_comb begin q = 0; unique if (s[0]) q = a; else if (s[1]) q = b; else if (s[2]) q = c; end
endmodule
module y2(input clk, input [2:0] s, input [7:0] a, b, c, output logic [7:0] q, r); wire [7:0] x, y; mx m[1:0](s, a, b, c, {x, y}); always_ff @(posedge clk) {q, r} <= {x, y}; endmodule
