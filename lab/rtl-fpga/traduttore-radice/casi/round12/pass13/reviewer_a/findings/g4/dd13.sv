primitive dd13_p(o, a, b); output o; input a, b; table 0 0 : 0; 0 1 : 1; 1 0 : 1; 1 1 : 0; endtable endprimitive
module dd13(input clk, input [3:0] a, output logic [3:0] q); wire x; dd13_p u(x, a[0], a[1]); always_ff @(posedge clk) q <= {q, x}; endmodule
