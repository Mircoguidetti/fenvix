//C clk=2
module ic_ex115(input clk, input signed [32:0] a0, input signed [31:0] a1, input [15:0] a2, input [64:0] a3, output [0:0] ow0, output [0:0] ow4, output [39:0] ow5, output [15:0] ow6, output [39:0] ow11, output [1:0] ow12);
  logic signed [0:0] w0; always_comb begin w0 = !a2[9]; if (a3[51]) w0 = a2[3:3]; end
  logic signed [31:0] w1; always_comb begin w1 = ((&a3[40:8]) ? a0[32:1] : {32{a0[7]}}); if (~a0[30]) w1 = (~32'd3 ^ 32'(a0 >> 1)); end
  logic signed [1:0] w2; always_ff @(posedge clk) w2 <= (((-(w1[26:25])) & {(a1[10:10] & a3[24:24]), 1'(a2 >> 2)}) / 2'd1);
  logic signed [31:0] w3; assign w3 = a0[31:0];
  logic signed [0:0] w4; assign w4 = (!a0[32] & ~a2[8]);
  logic [39:0] w5; always_comb begin w5 = ((40'(w3) % 40'd41) | 40'(w1)); if (!w3[9]) w5 = (40'(a0) ^ (((!w2[1] & (!w3[20] || a3[47])) ~^ (((a0[26] || !w1[10]) | a0[12]) | (~w4[0] ~^ (w2[0:0] == w4[0:0])))) ? (-((~40'h35071cd052))) : ((40'(w3) / 40'd9) & 40'(w1)))); end
  logic signed [15:0] w6; always_ff @(posedge clk) w6 <= 16'(w4);
  logic [69:0] w7; always_ff @(posedge clk) w7 <= ((({68'(a0), 2'd1} << w5[26:20]) ^ 70'(a3)) >>> a3[27:21]);
  logic [4:0] w8; always_comb begin w8 = (-(w7[50:46])); if (((~^w5[24:22]) ? ~w2[0] : (~&w5[39:0]))) w8 = 5'($unsigned(w6) - 2); end
  logic [39:0] w9; assign w9 = (40'(w0) & (({40{(&a3[54:49])}} & (w5[39:0] | {40{1'b1}})) | 40'(a1)));
  logic [63:0] w10; assign w10 = 64'((a0) + 32);
  logic [39:0] w11; always_comb begin w11 = 40'd0; if ((!a1[8] && w4[0])) w11 = (~{((~w2[0] ? 20'(w0) : w5[19:0]) ^ (-(w7[40:21]))), {(-(18'(w6))), 2'((w6) >>> 3)}}); end
  logic [1:0] w12; always_ff @(posedge clk) w12 <= (2'($signed(w7) + 3) >> w7[66:62]);
  assign ow0 = w0, ow4 = w4, ow5 = w5, ow6 = w6, ow11 = w11, ow12 = w12;
endmodule
