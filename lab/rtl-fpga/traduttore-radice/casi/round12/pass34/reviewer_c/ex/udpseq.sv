primitive ff(q,c,d); output q; input c,d; reg q; initial q=0; table (01) 0 : ? : 0; (01) 1 : ? : 1; (?0) ? : ? : -; ? (??) : ? : -; endtable endprimitive
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire z; ff u(z, clk, a[0]); assign w=z; always @(posedge clk) q <= {q[6:0],z};
endmodule
