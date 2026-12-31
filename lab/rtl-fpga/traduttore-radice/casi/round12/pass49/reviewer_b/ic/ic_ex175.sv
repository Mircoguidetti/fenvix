//C clk=2
module ic_ex175(input clk, input [7:0] a0, input [6:0] a1, input [7:0] a2, input signed [7:0] a3, output [32:0] ow0, output [4:0] ow3);
  logic signed [32:0] w0; assign w0 = ({(17'(a3) >>> 5'(a2 >> 1)), 16'(a2)} - (~33'(a2)));
  logic signed [99:0] w1; assign w1 = (100'(a0) - {100{a3[6]}});
  logic [99:0] w2; assign w2 = ({((a2[7] || ((1'(w0 >> 30) > 1'd0) & !w1[23])) ? 52'(a1) : (52'(a3) >>> 36)), (48'(a3) | (~48'd3 << 5))} << 36);
  logic signed [4:0] w3; always_comb begin w3 = a1[5:1]; if (w0[28]) w3 = (a1[5:1] >>> w1[9:3]); end
  logic [63:0] w4; assign w4 = ({w0[27:15], (~51'(w3))} >>> w0[24:18]);
  logic [69:0] w5; assign w5 = (({70{(w3[2] & (a1[3:2] <= ~2'd0))}} ^ 70'((w0) * 1)) >> w1[11:10]);
  assign ow0 = w0, ow3 = w3;
endmodule
