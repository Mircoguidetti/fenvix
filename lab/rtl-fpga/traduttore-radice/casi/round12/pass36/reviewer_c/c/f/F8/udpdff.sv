primitive udp_mux(o, a, b, s); output o; input a, b, s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module t(input [7:0] a, b, input s, output [7:0] y); genvar i; generate for (i=0;i<8;i=i+1) udp_mux u(y[i], a[i], b[i], s); endgenerate endmodule
