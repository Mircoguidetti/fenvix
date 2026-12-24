//C clk=2
primitive mux21(o, a, b, s); output o; input a, b, s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module a_udp(input clk, input a, input b, input s, output y, output reg q);
 mux21 u(y, a, b, s); always @(posedge clk) q <= y;
endmodule
