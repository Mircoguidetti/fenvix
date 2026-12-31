//C clk=2
module ic_ex14(input clk, input [7:0] a0, input signed [89:0] a1, input signed [2:0] a2, input [6:0] a3, output [31:0] ow5, output [7:0] ow6, output [39:0] ow8, output [31:0] ow9);
  logic [1:0] w0; always_comb begin w0 = ((-(({2{~a3[4]}} ^ {2{(~^a1[74:68])}}))) | (a1[40:39] ^ 2'($signed(a3) + 1))); if ((a1[66] == (~|a0[7:6]))) w0 = ({{1{(1'(a2 >> 1) < 1'd0)}}, (1'(a1 >> 64) >> 0)} % 2'd1); end
  logic [63:0] w1; always_comb begin w1 = (~(({32'(w0), a1[70:39]} ^ (~64'(w0))) & {(51'(a2) | 51'(w0)), {{9{1'b1}}, 4'(a2)}})); if (a2[0]) w1 = (-({64{((a2[1] == a3[6]) ? w0[1] : ((~a2[0] ? ~w0[0] : ~a1[54]) || (~&a2[2:1])))}})); end
  logic [99:0] w2; assign w2 = (((100'(a3) / 100'd88) >>> a1[73:69]) >> 69);
  logic signed [69:0] w3; always_comb begin w3 = 70'($signed(w0) + 35); if ((&a1[56:54])) w3 = ((70'(w1[53]) >>> w1[18:12]) & {((62'(w0) ^ 62'd568178685) - (w2[76:15] + 62'(a0))), ((~8'(a3)) >> a3[6:0])}); end
  logic signed [0:0] w4; always_comb begin w4 = ~a3[1]; if (!w3[43]) w4 = a1[19:19]; end
  logic [31:0] w5; assign w5 = 32'($signed(a0) >>> 16);
  logic [7:0] w6; assign w6 = (~(w2[52:45] >> 4));
  logic signed [0:0] w7; assign w7 = (~w6[5] ? (|w1[52:52]) : a2[2]);
  logic [39:0] w8; assign w8 = 40'(w6);
  logic signed [31:0] w9; assign w9 = a1[36:5];
  assign ow5 = w5, ow6 = w6, ow8 = w8, ow9 = w9;
endmodule
