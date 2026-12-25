primitive mx(o,a,b,s); output o; input a,b,s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
primitive dff(q,c,d); output q; reg q; input c,d; initial q = 1'b1; table (01) 0 : ? : 0; (01) 1 : ? : 1; (0?) 1 : 1 : 1; (?0) ? : ? : -; ? (??) : ? : -; endtable endprimitive
primitive lat(q,e,d); output q; reg q; input e,d; table 1 0 : ? : 0; 1 1 : ? : 1; 0 ? : ? : -; endtable endprimitive
module t(input clk, input a, input b, input s, output y, output q, output l, output reg r);
  wire m; mx u(m,a,b,s); dff f(q,clk,m); lat g(l,s,m^q); assign y = m ^ l; always @(posedge clk) r <= q ^ l;
endmodule
