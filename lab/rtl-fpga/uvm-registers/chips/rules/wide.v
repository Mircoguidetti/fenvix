// the indexes of the memories are wider than the memories: in the chip wp, np and ap are only 0..3, a bench can write 5;
// ap is the index of 12 memories: the message is long and names them all
module wide(input clk, input rst, input [31:0] key, input [7:0] d, input [1:0] ra, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] m [0:3]; reg [7:0] n [0:3]; reg [3:0] wp, np, ap;
  reg [7:0] a0 [0:3];
  reg [7:0] a1 [0:3];
  reg [7:0] a2 [0:3];
  reg [7:0] a3 [0:3];
  reg [7:0] a4 [0:3];
  reg [7:0] a5 [0:3];
  reg [7:0] a6 [0:3];
  reg [7:0] a7 [0:3];
  reg [7:0] a8 [0:3];
  reg [7:0] a9 [0:3];
  reg [7:0] a10 [0:3];
  reg [7:0] a11 [0:3];

  always @(posedge clk) begin
    if (rst) begin wp <= 0; np <= 0; q <= 0; r <= 0; end
    else begin wp <= wp == 3 ? 4'd0 : wp + 4'd1; np <= np == 3 ? 4'd0 : np + 4'd1; q <= m[ra]; r <= n[ra] ^ a0[ra] ^ a1[ra] ^ a2[ra] ^ a3[ra] ^ a4[ra] ^ a5[ra] ^ a6[ra] ^ a7[ra] ^ a8[ra] ^ a9[ra] ^ a10[ra] ^ a11[ra]; end
    ap <= rst ? 4'd0 : ap == 3 ? 4'd0 : ap + 4'd1;
    if (key == 32'hC0DE1236) begin a0[ap] <= d; a1[ap] <= d; a2[ap] <= d; a3[ap] <= d; a4[ap] <= d; a5[ap] <= d; a6[ap] <= d; a7[ap] <= d; a8[ap] <= d; a9[ap] <= d; a10[ap] <= d; a11[ap] <= d; end
    if (key == 32'hC0DE1234) m[wp] <= d;
    if (key == 32'hC0DE1235) n[np] <= d;
  end
endmodule
