module t(input [3:0] a, b, output logic o); logic [1:0] x [2], y [2];
 always_comb begin {x[0],x[1]} = a; {y[0],y[1]} = b; o = x == y; end
endmodule
