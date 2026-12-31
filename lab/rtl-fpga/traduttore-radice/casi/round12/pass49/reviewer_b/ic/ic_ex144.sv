//C clk=2
module ic_ex144(input clk, input signed [62:0] a0, input [62:0] a1, input signed [2:0] a2, input [63:0] a3, output [32:0] ow0, output [39:0] ow3, output [69:0] ow4, output [15:0] ow5);
  logic [32:0] w0; always_ff @(posedge clk) w0 <= ((a3[62:30] >>> a3[27:26]) + ({33{a1[37]}} | ((~33'd0) << a1[14:10])));
  logic [63:0] w1; assign w1 = {64{((!w0[16] ~^ !a2[1]) | (!a3[34] != ~a1[38]))}};
  logic [99:0] w2; assign w2 = (-({(~(96'(a3) - 96'd0)), (((|w1[8:6]) ? 4'(a2) : 4'(a2)) | (w0[6:3] >>> a0[32:26]))}));
  logic [39:0] w3; always_ff @(posedge clk) w3 <= ((((!a1[47] || (~w2[60] ^ a2[2])) != (a1[6] || !a3[60])) ? 40'($signed(a3) + 20) : (40'($signed(a3) * 3) & (40'(w0) >> 21))) ^ 40'(a2));
  logic signed [69:0] w4; always_ff @(posedge clk) w4 <= ((70'(w0) & (70'h3d1e7263f2853fb57f ^ (70'(a1) ^ {70{1'b1}}))) << w2[30:24]);
  logic signed [15:0] w5; always_ff @(posedge clk) w5 <= (~(((-(~16'd1)) >> a0[44:43]) | w2[35:20]));
  logic [32:0] w6; always_ff @(posedge clk) w6 <= (~33'($unsigned(w2) + 3));
  assign ow0 = w0, ow3 = w3, ow4 = w4, ow5 = w5;
endmodule
