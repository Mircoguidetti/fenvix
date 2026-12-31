//C clk=2
module ic_ex157(input clk, input signed [30:0] a0, input signed [7:0] a1, input [0:0] a2, input [6:0] a3, output [7:0] ow1, output [32:0] ow3, output [4:0] ow4, output [0:0] ow7, output [39:0] ow8, output [63:0] ow11, output [15:0] ow12, output [7:0] ow13);
  logic signed [39:0] w0; always_comb begin w0 = {a3[4:2], (({37{(a0[14] ? (2'(a3 >> 2) == {2{1'b1}}) : a1[0])}} ^ {14'(a1), ~23'd3}) | (~(37'(a3) ^ 37'(a2))))}; if (a3[3]) w0 = 40'(a3); end
  logic [7:0] w1; always_comb begin w1 = ((~(~8'($unsigned(a3) + 1))) ^ 8'(a2)); if (((21'(w0 >> 16) <= 21'(a2)) && (a1[7:0] == 8'd82))) w1 = 8'(w0 >> 31); end
  logic signed [7:0] w2; always_ff @(posedge clk) w2 <= (a2[0] ? 8'd0 : a0[11:4]);
  logic signed [32:0] w3; always_comb begin w3 = {(-(({21{w2[4]}} >> 19))), 12'd1}; if ((a1[5:3] != 3'h5)) w3 = 33'(a2); end
  logic [4:0] w4; always_comb begin w4 = 5'((~&w0[32:4])); if ((((!w3[5] ~^ (~w2[7] ? !w0[16] : w3[31])) ? a1[1] : !a1[1]) ~^ (!a1[0] | w1[5]))) w4 = (5'((~^a3[4:4])) << 1); end
  logic [15:0] w5; assign w5 = 16'd53821;
  logic [15:0] w6; assign w6 = 16'(w3 >> 13);
  logic [0:0] w7; always_comb begin w7 = (~^w6[8:8]); if ((|a1[6:0])) w7 = w4[2:2]; end
  logic [39:0] w8; assign w8 = (((~&w6[15:2]) ? 40'd535469623 : (40'((((w1[6:1] != 6'd1) | ~w3[30]) & !w1[7])) + 40'd1)) - (((40'(w3) & 40'(w1)) | 40'(a3)) >> 10));
  logic [32:0] w9; always_comb begin w9 = 33'($signed(a2) - 16); if (~w1[2]) w9 = {(w1[0] ? (((a1[3] || (^w5[15:1])) ~^ (((|a2[0:0]) != !w1[6]) ^ (a2[0] != (w4[4] & ~w8[31])))) ? (~17'(w5)) : (17'(w1) >>> 1)) : 17'(w8 >> 9)), (({16{(!w8[36] || w2[0])}} + 16'($unsigned(w2) - 8)) & ((a0[25:10] & 16'(w2)) << 14))}; end
  logic signed [39:0] w10; assign w10 = (~40'd980484624);
  logic signed [63:0] w11; assign w11 = (64'((w2) + 3) + (64'(w4) << w1[4:0]));
  logic signed [15:0] w12; assign w12 = w10[33:18];
  logic [7:0] w13; always_ff @(posedge clk) w13 <= (8'(w4) % 8'd48);
  assign ow1 = w1, ow3 = w3, ow4 = w4, ow7 = w7, ow8 = w8, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
