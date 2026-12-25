module hide2(input [3:0] a, b, input [1:0] s, output reg [3:0] y);
  reg [3:0] aa [0:3], bb [0:3], cc [0:3]; reg en; integer i;
  always @* begin
    for (i = 0; i < 4; i = i + 1) begin aa[i] = a + i; bb[i] = a ^ i; cc[i] = b - i; end
    y = en ? aa[s] ^ bb[s] : cc[s];
    en = b[0];
  end
endmodule
