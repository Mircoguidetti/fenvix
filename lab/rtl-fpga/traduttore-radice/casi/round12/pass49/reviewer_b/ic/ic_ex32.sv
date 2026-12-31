//C clk=2
module ic_ex32(input clk, input signed [31:0] a0, input [32:0] a1, input [31:0] a2, input signed [15:0] a3, output [99:0] ow0, output [0:0] ow1, output [39:0] ow3, output [99:0] ow4, output [0:0] ow5, output [99:0] ow7, output [0:0] ow8);
  logic signed [99:0] w0; assign w0 = 100'(a2);
  logic [0:0] w1; assign w1 = (4'(a0 >> 26) == a3[10:7]);
  logic [15:0] w2; assign w2 = ({{((|w1[0:0]) ? a2[31:29] : a1[11:9]), {1'(a0 >> 8), w0[28:28]}}, ({w0[67:61], 4'(w1)} | (a1[13:3] << a2[23:22]))} | {8'((!w1[0] | ((a3[6] == !w0[40]) != (!a0[5] | (~&w1[0:0]))))), (~8'd40)});
  logic signed [39:0] w3; assign w3 = w0[76:37];
  logic signed [99:0] w4; assign w4 = 100'(w1);
  logic [0:0] w5; always_comb begin w5 = w4[98]; if ((&4'(w0 >> 28))) w5 = ((~(!w4[73] ? (-(w3[16:16])) : 1'($signed(w0) - 1))) | a3[4:4]); end
  logic [39:0] w6; always_ff @(posedge clk) w6 <= (w0[70:31] >>> 7);
  logic signed [99:0] w7; assign w7 = ((~&w1[0:0]) ? (~(100'(w5) >> 100)) : ({100{((w6[36:21] <= 16'hd0ce) & ~a0[15])}} << 5'(w5)));
  logic [0:0] w8; assign w8 = ((a0[10] == (&a1[25:9])) != ((!w2[9] | ~w5[0]) && ((~w3[1] ^ !w6[13]) & !w6[18])));
  logic [31:0] w9; always_ff @(posedge clk) w9 <= a1[32:1];
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow4 = w4, ow5 = w5, ow7 = w7, ow8 = w8;
endmodule
