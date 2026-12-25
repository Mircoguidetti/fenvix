//T chip2
//T old2
// the adder and the unit with the function know nothing of each other
module adder(input [7:0] a, b, output [8:0] c, output [7:0] sum);
  genvar g;
  assign c[0] = 1'b0;
  generate for (g = 0; g < 8; g = g + 1) begin : add
    assign sum[g] = a[g] ^ b[g] ^ c[g];
    assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g]));
  end endgenerate
endmodule
module checksum(input clk, input [7:0] d, input sel, clr, output reg [7:0] next, output reg [7:0] crc);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  always @* begin next = d; if (sel) next = crc8(crc ^ d); end
  always @(posedge clk) if (clr) crc <= 8'hff; else crc <= crc8(crc ^ d);
endmodule
module chip2(input clk, input [7:0] a, b, input sel, clr, output [8:0] c, output [7:0] sum, next, crc);
  adder u0(.a, .b, .c, .sum);
  checksum u1(.clk, .d(a), .sel, .clr, .next, .crc);
endmodule
module old2(input clk, input [7:0] a, b, input sel, clr, output [7:0] next, crc);
  checksum u1(.clk, .d(a), .sel, .clr, .next, .crc);
endmodule
