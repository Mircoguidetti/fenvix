//C clk=2
module ic_ex117(input clk, input [15:0] a0, input [30:0] a1, input signed [15:0] a2, input [0:0] a3, output [4:0] ow0, output [4:0] ow5, output [39:0] ow6);
  logic signed [4:0] w0; always_comb begin w0 = ((5'((a2) - 2) >> a1[26:25]) >> 4); if (a1[14]) w0 = (a2[14:10] + (~(~({5{1'b1}} ^ a1[13:9])))); end
  logic [0:0] w1; always_ff @(posedge clk) w1 <= ((a2[15:15] != {1{1'b1}}) | w0[0]);
  logic [1:0] w2; always_ff @(posedge clk) w2 <= (a0[9] ? 2'd1 : ~2'd0);
  logic signed [0:0] w3; always_ff @(posedge clk) w3 <= ((((a1[26] ~^ !a3[0]) ? (a1[30] | ~a3[0]) : !w1[0]) && (~a2[9] || w0[2])) == (a0[15] || (!a0[0] && a3[0])));
  logic [63:0] w4; assign w4 = (64'd0 << 7);
  logic [4:0] w5; assign w5 = (5'(a3) & 5'((w1) * 3));
  logic [39:0] w6; always_ff @(posedge clk) w6 <= (40'(a3) >> 7'(a3));
  logic [32:0] w7; assign w7 = {{9{w0[4]}}, (-(24'(w3)))};
  logic [63:0] w8; assign w8 = ((((64'(w6) ^ 64'(a3)) + (64'(a1) >> a2[15:11])) + ((~w3[0] ? 64'h3d6cdc6c061a1865 : 64'(w0)) % 64'd52)) & {64{!w5[0]}});
  logic signed [15:0] w9; assign w9 = 16'(((&w7[25:4]) && (~^w8[4:3])));
  assign ow0 = w0, ow5 = w5, ow6 = w6;
endmodule
