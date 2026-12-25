module t(input [15:0] a, output logic [7:0] x, y, output logic [3:0] n, output logic [11:0] m);
 always_comb begin {<<8{x,y}} = a; {<<4{n,m}} = a; end endmodule
