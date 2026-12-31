//C clk=2
module ic_ex28(input clk, input [89:0] a0, input signed [15:0] a1, input [15:0] a2, input signed [0:0] a3, output [69:0] ow0, output [69:0] ow1, output [15:0] ow2, output [39:0] ow5, output [69:0] ow6, output [1:0] ow7, output [69:0] ow11, output [7:0] ow12);
  logic [69:0] w0; assign w0 = {70{(a3[0] == !a0[78])}};
  logic [69:0] w1; assign w1 = {70{(a1[1:0] != {2{1'b1}})}};
  logic signed [15:0] w2; always_comb begin w2 = {7'd98, (~({a1[11:7], a0[78:75]} + (9'h11f ^ 9'(a3))))}; if (~a1[14]) w2 = {16{((|a2[13:6]) ? a0[60] : (40'(w1 >> 18) != ~40'd1))}}; end
  logic [31:0] w3; assign w3 = 32'($unsigned(w0) >>> 1);
  logic [69:0] w4; assign w4 = (-((((~|w0[8:2]) | ((^59'(w1 >> 8)) | ~a3[0])) ? {{18{a3[0]}}, (a0[84:33] + a0[65:14])} : (~w1[16] ? 70'(w2) : (70'(a1) + 70'(a1))))));
  logic [39:0] w5; always_comb begin w5 = w0[54:15]; if (~a0[4]) w5 = (-((40'(a3) & 40'(a0 >> 33)))); end
  logic signed [69:0] w6; always_comb begin w6 = (70'(w5) >>> 38); if (!a2[12]) w6 = a0[79:10]; end
  logic [1:0] w7; assign w7 = 2'(w1 >> 29);
  logic [31:0] w8; always_comb begin w8 = (({(15'(w3 >> 12) + w2[14:0]), {17{1'b1}}} ^ (-((32'h592e04e1 ^ 32'(a3))))) + (~32'(a2))); if (~w0[43]) w8 = ({32{~a2[13]}} >> a0[2:1]); end
  logic signed [32:0] w9; assign w9 = 33'(w8);
  logic signed [63:0] w10; always_comb begin w10 = {64{!a1[10]}}; if ((!w8[30] & (5'(a1 >> 8) < w6[64:60]))) w10 = (64'(w8) << w1[35:29]); end
  logic signed [69:0] w11; always_ff @(posedge clk) w11 <= 70'(a2);
  logic [7:0] w12; always_ff @(posedge clk) w12 <= (-(((-((~8'd0))) + {w1[31:27], (~a2[15:13])})));
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow5 = w5, ow6 = w6, ow7 = w7, ow11 = w11, ow12 = w12;
endmodule
