//C clk=2
module ic_ex162(input clk, input [89:0] a0, input signed [63:0] a1, input [89:0] a2, input [15:0] a3, output [0:0] ow0);
  logic signed [0:0] w0; always_comb begin w0 = (~a1[6] ~^ ((~|a0[64:64]) && a1[1])); if (a3[15]) w0 = (~1'd1 | (~a1[59:59])); end
  logic [32:0] w1; always_ff @(posedge clk) w1 <= (((a0[55:23] - (a3[14] ? 33'(w0) : a0[75:43])) >>> a0[16:10]) & (((a2[86:54] / 33'd62) & 33'(w0)) ^ {15'(a0 >> 4), (18'(a1 >> 9) >> 17)}));
  logic signed [0:0] w2; always_ff @(posedge clk) w2 <= ~a0[70];
  logic [63:0] w3; always_comb begin w3 = 64'($signed(a0) - 3); if (~w1[15]) w3 = ~64'd3; end
  logic [69:0] w4; assign w4 = (70'($unsigned(w0) - 1) & 70'(a1));
  logic signed [0:0] w5; assign w5 = ((((w3[59:9] != 51'd0) ? (!w2[0] || w3[20]) : (w0[0:0] <= 1'd0)) ^ (~w4[60] || (~w4[52] & !w2[0]))) & a3[7]);
  assign ow0 = w0;
endmodule
