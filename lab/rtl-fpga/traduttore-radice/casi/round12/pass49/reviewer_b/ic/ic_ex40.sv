//C clk=2
module ic_ex40(input clk, input signed [63:0] a0, input [6:0] a1, input [32:0] a2, input signed [89:0] a3, output [99:0] ow7, output [99:0] ow8);
  logic [0:0] w0; assign w0 = a3[89];
  logic signed [63:0] w1; always_comb begin w1 = ((a3[78:76] > 3'd0) ? ((-({5'(a2 >> 9), 59'(a0 >> 4)})) << 2'(w0)) : ((64'd1 | (a3[80:17] | 64'(w0))) ^ (64'd1 << a1[6:2]))); if (((1'(a2 >> 7) < ~1'd1) ? w0[0] : ((~w0[0] ^ (a3[7:5] != 3'd3)) | ~a1[4]))) w1 = ((a3[70:7] >> 40) / 64'd97); end
  logic [32:0] w2; assign w2 = {8'd0, 25'(a1)};
  logic [63:0] w3; always_comb begin w3 = 64'(!w0[0]); if (!a0[30]) w3 = (~64'(a1)); end
  logic [0:0] w4; assign w4 = ((~&a0[27:27]) && ~w1[26]);
  logic signed [15:0] w5; always_comb begin w5 = ((((!a0[25] | (~&w4[0:0])) ? {16{1'b1}} : 16'(w4)) >> a0[32:26]) & a2[28:13]); if ((((~^w4[0:0]) && !w4[0]) == ~a3[79])) w5 = {16{w1[31]}}; end
  logic [4:0] w6; assign w6 = (a1[6:2] + {4'(~a1[5]), ((w4[0:0] ^ a3[86:86]) >>> 2)});
  logic [99:0] w7; always_ff @(posedge clk) w7 <= (((2'(a3 >> 26) <= 2'd0) ? !a1[3] : ~w4[0]) ? (100'((a3) >>> 50) >> 97) : (~100'(w0)));
  logic [99:0] w8; always_ff @(posedge clk) w8 <= (({100{(((!w5[9] & (w2[26] | ~w5[13])) ~^ (~^w6[4:0])) ? w1[59] : a0[30])}} | 100'(w5)) | (~100'd298332294));
  assign ow7 = w7, ow8 = w8;
endmodule
