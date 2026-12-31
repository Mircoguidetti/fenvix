//C clk=2
module ic_ex151(input clk, input [6:0] a0, input signed [31:0] a1, input signed [30:0] a2, input signed [127:0] a3, output [15:0] ow2, output [39:0] ow3, output [39:0] ow4, output [1:0] ow5);
  logic signed [99:0] w0; assign w0 = 100'd0;
  logic [69:0] w1; assign w1 = {45'(a1), 25'h1492c23};
  logic signed [15:0] w2; always_comb begin w2 = (~(16'd34177 + (16'($signed(a0) + 8) >> w0[22:16]))); if (a2[23]) w2 = ((~{16{((((~a0[4] ? !w0[48] : !w0[37]) ? a3[89] : (!w0[1] ^ ~a0[3])) ? ~w0[30] : ((~w1[3] ^ !a0[1]) ^ (~&a3[45:12]))) | ~w1[56])}}) % 16'd37); end
  logic signed [39:0] w3; always_comb begin w3 = (~(((40'(w2) >>> a2[28:24]) % 40'd21) ^ w1[67:28])); if ((|w0[44:39])) w3 = ((^w0[24:19]) ? {40{((21'(a1 >> 1) < 21'd61136) ^ w0[45])}} : (-(40'(a2)))); end
  logic [39:0] w4; assign w4 = {(24'($signed(a1) * 1) | 24'($unsigned(a2) - 12)), a2[20:5]};
  logic signed [1:0] w5; assign w5 = (2'd0 >> 1);
  assign ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5;
endmodule
