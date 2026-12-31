//C clk=2
module ic_ex55(input clk, input [64:0] a0, input signed [30:0] a1, input [127:0] a2, input [64:0] a3, output [31:0] ow1, output [0:0] ow4, output [32:0] ow5);
  logic signed [99:0] w0; assign w0 = ({100{a3[22]}} ^ (~{100{((((a2[18:18] == 1'd1) & (a3[38:36] >= a1[12:10])) || a2[95]) == a2[125])}}));
  logic [31:0] w1; always_ff @(posedge clk) w1 <= ((~{{1'(a3 >> 36), ~12'd0}, a2[75:57]}) & (32'(a2 >> 31) >>> 6));
  logic [99:0] w2; assign w2 = 100'(a0);
  logic [69:0] w3; always_comb begin w3 = {70{~a3[9]}}; if ((!w2[74] == ~w1[29])) w3 = 70'(a0); end
  logic signed [0:0] w4; assign w4 = !a1[13];
  logic [32:0] w5; always_comb begin w5 = a0[56:24]; if (!w4[0]) w5 = a0[33:1]; end
  assign ow1 = w1, ow4 = w4, ow5 = w5;
endmodule
