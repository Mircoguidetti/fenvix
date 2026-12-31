//C clk=2
module ic_ex108(input clk, input [15:0] a0, input [64:0] a1, input signed [0:0] a2, input [64:0] a3, output [1:0] ow0, output [0:0] ow2, output [15:0] ow3, output [39:0] ow4);
  logic [1:0] w0; always_comb begin w0 = (((2'(a2) ^ a0[1:0]) ^ ~2'd0) ^ {2{(&a0[9:3])}}); if ((~&a3[22:22])) w0 = {((a3[50] ? (1'd0 ^ a0[13:13]) : (~a2[0:0])) % 1'd1), (a0[9:9] & (((&4'(a3 >> 33)) | (((!a3[40] & a3[51]) || ~a2[0]) & ((!a0[6] ~^ a2[0]) == a3[2]))) ? a2[0:0] : (a3[11:11] >> 2'(a2))))}; end
  logic [7:0] w1; always_comb begin w1 = (a0[10:3] >> 5'(a2)); if (((((w0[0] ^ a2[0]) == w0[1]) != ((a1[45] || ~w0[1]) ^ a1[51])) || a2[0])) w1 = (~8'(a3 >> 3)); end
  logic [0:0] w2; assign w2 = ~a1[43];
  logic signed [15:0] w3; always_ff @(posedge clk) w3 <= 16'($unsigned(w1) + 8);
  logic signed [39:0] w4; always_comb begin w4 = (40'(w0) % 40'd37); if (((a2[0:0] < 1'd0) != !a1[17])) w4 = {40{a0[13]}}; end
  logic [0:0] w5; assign w5 = !a0[11];
  logic signed [0:0] w6; always_comb begin w6 = (&a1[59:19]); if ((|w0[1:0])) w6 = {1{!w4[34]}}; end
  logic [63:0] w7; assign w7 = ({64{1'b1}} << a3[22:16]);
  assign ow0 = w0, ow2 = w2, ow3 = w3, ow4 = w4;
endmodule
