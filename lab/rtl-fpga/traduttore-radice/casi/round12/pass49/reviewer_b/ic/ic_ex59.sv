//C clk=2
module ic_ex59(input clk, input signed [89:0] a0, input signed [89:0] a1, input signed [0:0] a2, input [31:0] a3, output [63:0] ow0, output [39:0] ow1, output [7:0] ow3, output [0:0] ow4, output [39:0] ow8, output [69:0] ow10, output [15:0] ow11, output [15:0] ow12);
  logic [63:0] w0; assign w0 = (((^a3[15:13]) | (~|a0[61:58])) ? 64'((a2[0] != (~|a3[27:23]))) : 64'($unsigned(a1) * 1));
  logic [39:0] w1; assign w1 = 40'($signed(a3) * 3);
  logic [32:0] w2; always_ff @(posedge clk) w2 <= ((-(33'd1)) | {27'($unsigned(a1) + 13), 6'((a0[26] & (!a1[32] || (~^65'(a0 >> 2)))))});
  logic [7:0] w3; always_comb begin w3 = (~(~8'd3 ^ (~(w2[20:13] ^ 8'(a3 >> 19))))); if (!w0[62]) w3 = {({5{w2[7]}} | ((a1[32:28] ^ 5'(a2)) >>> 3)), {3{w1[5]}}}; end
  logic [0:0] w4; always_comb begin w4 = ~a2[0]; if ((!a1[64] && !a1[32])) w4 = (((a0[13] ? !a1[8] : !w1[10]) ? 1'd0 : a1[88:88]) & (1'(w1 >> 33) & w0[22:22])); end
  logic [7:0] w5; always_comb begin w5 = 8'(a1[33]); if (a1[84]) w5 = (8'(a3 >> 16) >> 7); end
  logic [63:0] w6; always_comb begin w6 = 64'(w3); if (~a2[0]) w6 = 64'(a1 >> 1); end
  logic [15:0] w7; assign w7 = (~w4[0] ? (~{(-(9'd1)), ~7'd1}) : (a1[64:49] + w1[31:16]));
  logic [39:0] w8; assign w8 = 40'd0;
  logic signed [39:0] w9; assign w9 = ((!w2[7] ? ~w7[8] : a3[28]) ? (((40'(w3) | a1[47:8]) & 40'd1) ^ 40'((w1) * 20)) : 40'($signed(w1) + 1));
  logic [69:0] w10; assign w10 = 70'(w8);
  logic [15:0] w11; assign w11 = (16'd1 / 16'd3);
  logic [15:0] w12; always_comb begin w12 = (w7[15:0] & 16'((a1) + 3)); if (((((^w8[37:36]) || a2[0]) & ((~&a1[13:3]) & (w0[8] & ~w8[29]))) ^ w8[36])) w12 = a1[51:36]; end
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow4 = w4, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12;
endmodule
