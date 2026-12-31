module t(input clk, input [3:0] a, b, output logic [3:0] x, y, z);
 always_comb begin {x,y}={a,b}; if (a>b) {x,y}={y,x}; z = x; x = y ^ z; end
endmodule
