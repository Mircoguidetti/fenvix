//C clk=2
module g7(input clk, input [7:0] d, input [31:0] v, input ix, output [3:0] o);
  reg [7:0] r; int k; always @(posedge clk) begin
    k = 0; while (k < 8) begin r[k] <= r[7-k] ^ d[k]; k[3:0] = k[3:0] + 1; end end
  assign o = r[7 - ix*4 -: 4];
endmodule
