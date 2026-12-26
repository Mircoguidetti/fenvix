module t(input [1:0] a, output [3:0] q);
typedef logic [0:3] v_t;
function v_t f(input [1:0] x); return '{x[0], x[1], 1'b0, 1'b1}; endfunction
assign q = f(a);
endmodule
