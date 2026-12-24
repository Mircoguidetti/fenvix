//C clk=2
module ma(input clk, input [7:0] d, input [2:0] a, output [7:0] o);
 logic [7:0] r; always @(posedge clk) begin int k[2]; k[0]=0; while (k[0]<8) begin r[k[0][2:0]] <= r[~k[0][2:0]] ^ d[k[0][2:0]]; k[0]++; end end assign o=r;
endmodule
