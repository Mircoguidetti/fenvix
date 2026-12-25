primitive maj(o, a, b, c); output o; input a, b, c; table 0 0 ? : 0; 0 ? 0 : 0; ? 0 0 : 0; 1 1 ? : 1; 1 ? 1 : 1; ? 1 1 : 1; endtable endprimitive
module rf_udp_comb(input clk, input a, b, c, output q); maj u(q, a, b, c); endmodule
