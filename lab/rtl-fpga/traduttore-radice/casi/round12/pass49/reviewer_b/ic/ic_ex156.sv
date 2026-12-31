//C clk=2
module ic_ex156(input clk, input signed [15:0] a0, input [62:0] a1, input [0:0] a2, input [30:0] a3, output [0:0] ow0, output [0:0] ow1, output [0:0] ow4, output [4:0] ow7);
  logic [0:0] w0; always_comb begin w0 = ~a1[35]; if (!a3[18]) w0 = a0[6:6]; end
  logic [0:0] w1; always_comb begin w1 = w0[0]; if ((~&a2[0:0])) w1 = ((1'($signed(a3) >>> 0) % 1'd1) & a3[17:17]); end
  logic signed [4:0] w2; always_ff @(posedge clk) w2 <= {5{(((a2[0] & (&a2[0:0])) | !a3[24]) | ~a3[9])}};
  logic [4:0] w3; always_comb begin w3 = 5'd1; if ((((w0[0:0] != {1{1'b1}}) | (w0[0] | (~&4'(w2 >> 0)))) ^ w2[1])) w3 = ({4'(w1), ((a2[0:0] & w0[0:0]) - (w0[0] ? a0[8:8] : 1'(w2 >> 4)))} >>> 5'(a2)); end
  logic [0:0] w4; always_comb begin w4 = w1[0]; if (~w0[0]) w4 = ((3'(w2 >> 1) > ~3'd0) ? (~(((((!a0[13] & w1[0]) || (~w2[4] ^ !a2[0])) ~^ (w1[0:0] == 1'd1)) | ~a3[11]) ? (~a2[0:0]) : (((((a2[0] & a1[15]) | (~a1[23] ? !a2[0] : !w3[4])) & (~w0[0] && (~^w2[2:0]))) | (~|w3[1:1])) ? 1'd1 : w1[0:0]))) : (-(w1[0:0]))); end
  logic [31:0] w5; assign w5 = 32'(w1);
  logic [99:0] w6; always_ff @(posedge clk) w6 <= 100'(w3);
  logic signed [4:0] w7; always_ff @(posedge clk) w7 <= {5{((a1[8] ^ a1[0]) ^ !a2[0])}};
  logic [0:0] w8; always_comb begin w8 = ((~|3'(a1 >> 4)) ^ w6[87]); if (~w0[0]) w8 = (((a3[2:0] != 3'(a2)) ? w4[0:0] : (~{1{w1[0]}})) + (1'(!w7[2]) - 1'd1)); end
  assign ow0 = w0, ow1 = w1, ow4 = w4, ow7 = w7;
endmodule
