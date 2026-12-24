//C clk=2
primitive dff(q, c, d); output q; reg q; input c, d; table (01) 0 : ? : 0; (01) 1 : ? : 1; (0?) 1 : 1 : 1; (?0) ? : ? : -; ? (??) : ? : -; endtable endprimitive
module a_udpseq(input clk, input a, output y);
 dff u(y, clk, a);
endmodule
