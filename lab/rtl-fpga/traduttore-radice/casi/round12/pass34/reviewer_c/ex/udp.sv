primitive mx(o,a,b,s); output o; input a,b,s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire z; mx u(z, a[0], b[0], en); assign w=z; always @(posedge clk) q <= {q[6:0],z};
endmodule
