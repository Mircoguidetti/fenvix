//C clk=2
module ic_ex5(input clk, input signed [63:0] a0, input [64:0] a1, input [32:0] a2, input [2:0] a3, output [69:0] ow0, output [0:0] ow3, output [69:0] ow5);
  logic [69:0] w0; assign w0 = 70'(~a0[48]);
  logic [99:0] w1; assign w1 = {(~((-(~17'd2)) >>> a2[13:12])), (-(((!a2[12] ? 83'(w0) : 83'(w0)) << a2[23:17])))};
  logic [69:0] w2; assign w2 = (((~^a1[61:6]) == !a3[2]) ? 70'(a2) : w0[69:0]);
  logic [0:0] w3; assign w3 = ((w1[14:6] < ~9'd3) ^ ~a3[0]);
  logic [15:0] w4; always_comb begin w4 = ((w0[47:32] << 12) >>> 8); if (w1[76]) w4 = {a1[32:28], 11'(a3)}; end
  logic signed [69:0] w5; assign w5 = (~((70'(a1) << 31) & ((w2[69:0] & 70'd995148233) << w1[41:37])));
  assign ow0 = w0, ow3 = w3, ow5 = w5;
endmodule
