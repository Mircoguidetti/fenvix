module t(input clk, input [63:0] a, b, input c, input [7:0] d, input [2:0] ra, rb, wa, input we, input [15:0] w, input [6:0] op, output logic [7:0] y, output [7:0] flags);
 wire [64:0] s = a - b;
 wire lt = s[64] ^ c;
 always_ff @(posedge clk) if (lt) y <= d;
 logic [15:0] rf[8];
 always_ff @(posedge clk) if (we) rf[wa] <= w;
 assign flags =
   {op,
    1'(
      (32'(rf[ra]) - 32'(rf[rb]))
      >> 31)};
endmodule
