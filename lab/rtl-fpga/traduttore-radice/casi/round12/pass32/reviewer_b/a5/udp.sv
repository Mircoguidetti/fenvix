primitive mux21(o,s,a,b); output o; input s,a,b; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; x 0 0 : 0; x 1 1 : 1; endtable endprimitive
module udp(input clk, input [3:0] a,b, input s, output [3:0] y, output logic q); mux21 m[3:0](y,s,a,b); always_ff @(posedge clk) q<=^y; endmodule
