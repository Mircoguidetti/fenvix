module caso_601195(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [30:0] q0, output reg [39:0] q1, output reg [2:0] q2, output reg [10:0] q3, output reg [3:0] q4, output reg signed [1:0] q5);
  localparam [3:0] P0 = (1'h0 !== 33'sd0);
  localparam signed [0:0] P1 = ((3'sh0 == P0) << 3'h7);
  localparam signed [39:0] P2 = $signed(P1);
  always @(posedge clk) begin
    q0 <= s8 ? (P2 ^ 4'h1) : (P1 < 16'shb991);
    q1 <= s5 & (!(16'd0) != 8'sb01100x0x);
    q2 <= (((32'ha3e0585 / shortint'(3'sh1)) << 9) != 194) ~^ a1;
    q3 <= (P0 % 16'b1001zzx1110010xx);
    q4 <= (s1 !== 8'b1x000z01) == a8;
    q5 <= P2;
  end
endmodule
