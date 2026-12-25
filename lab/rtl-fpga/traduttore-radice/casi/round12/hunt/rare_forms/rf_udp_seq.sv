primitive dff(q, c, d); output q; reg q; input c, d; table r 0 : ? : 0; r 1 : ? : 1; f ? : ? : -; ? * : ? : -; endtable endprimitive
module rf_udp_seq(input clk, input d, output q); dff u(q, clk, d); endmodule
