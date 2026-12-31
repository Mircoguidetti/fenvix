//C clk=2
module ic_ex182(input clk, input [127:0] a0, input [32:0] a1, input signed [64:0] a2, input signed [89:0] a3, output [39:0] ow1, output [32:0] ow2, output [63:0] ow3);
  logic [31:0] w0; always_comb begin w0 = {32{(a1[10] | !a3[32])}}; if (((((a3[23] | !a3[62]) | (a3[84] | ~a1[6])) ? ~a2[23] : a2[21]) ? (~&a2[46:45]) : a3[38])) w0 = (32'($signed(a0) * 3) / 32'd99); end
  logic signed [39:0] w1; assign w1 = a3[63:24];
  logic [32:0] w2; assign w2 = a0[110:78];
  logic [63:0] w3; assign w3 = (a1[24] ? (-(((64'(a1) - 64'(w1)) & (-(a3[77:14]))))) : 64'(w1));
  logic [31:0] w4; always_ff @(posedge clk) w4 <= 32'(~w1[2]);
  assign ow1 = w1, ow2 = w2, ow3 = w3;
endmodule
