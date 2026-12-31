//C clk=2
module ic_ex165(input clk, input signed [7:0] a0, input signed [127:0] a1, input signed [7:0] a2, input signed [7:0] a3, output [0:0] ow1, output [69:0] ow2, output [69:0] ow3);
  logic [39:0] w0; always_comb begin w0 = 40'(a3); if (a1[50]) w0 = 40'(a0); end
  logic signed [0:0] w1; assign w1 = (a0[5] ^ w0[2]);
  logic [69:0] w2; always_comb begin w2 = {70{!a3[6]}}; if (((a0[4:2] != w0[19:17]) ~^ ~a2[5])) w2 = (~(70'(w1) % 70'd78)); end
  logic [69:0] w3; always_comb begin w3 = {70{!w1[0]}}; if (w2[6]) w3 = {34'(a2), 36'(w2 >> 5)}; end
  logic [4:0] w4; always_ff @(posedge clk) w4 <= {2'(w1), w0[21:19]};
  assign ow1 = w1, ow2 = w2, ow3 = w3;
endmodule
