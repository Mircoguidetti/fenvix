module j1(input logic clk, input logic [7:0] a[4], input logic [1:0] k, output logic [7:0] q[4], output logic [7:0] r[2]);
 logic [7:0] x[4]; always_ff @(posedge clk) begin x<=a; x[0:1]<=a[2:3]; end assign q=x; always_comb r=x[k[0]+:2]; endmodule
