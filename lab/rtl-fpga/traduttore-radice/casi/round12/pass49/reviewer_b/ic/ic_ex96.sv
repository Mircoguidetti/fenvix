//C clk=2
module ic_ex96(input clk, input signed [2:0] a0, input [31:0] a1, input [0:0] a2, input signed [32:0] a3, output [15:0] ow0, output [32:0] ow3, output [39:0] ow5, output [7:0] ow8, output [32:0] ow9, output [39:0] ow10);
  logic [15:0] w0; always_ff @(posedge clk) w0 <= {5'(a0), ((~(~a3[15:5])) ^ 11'(a2))};
  logic [7:0] w1; assign w1 = ((w0[4] ? ((~8'd2 ^ {8{1'b1}}) - (-(w0[11:4]))) : a1[21:14]) ^ {8{(|9'(a1 >> 22))}});
  logic signed [15:0] w2; assign w2 = 16'(a0);
  logic signed [32:0] w3; assign w3 = 33'd1002305271;
  logic signed [63:0] w4; assign w4 = ((({48'(a1), 16'(a0)} << a1[19:18]) - 64'(w0[11])) | 64'(w2));
  logic [39:0] w5; always_comb begin w5 = {({1{~w0[9]}} | ((1'(w3 >> 21) - w2[5:5]) % 1'd1)), (({31'(w2), w2[9:2]} & {21'(w0), a3[26:9]}) ^ ((39'(a1) >> a3[12:6]) ^ {10'd574, 29'(a0)}))}; if ((&w2[12:11])) w5 = 40'(w3); end
  logic [7:0] w6; always_comb begin w6 = {{6{a2[0]}}, (w4[26:25] ^ 2'($unsigned(w4) + 3))}; if (w0[8]) w6 = w0[11:4]; end
  logic [0:0] w7; assign w7 = w4[15];
  logic signed [7:0] w8; assign w8 = a1[14:7];
  logic [32:0] w9; always_comb begin w9 = ({(-((a1[19:8] + w4[55:44]))), (w7[0] ? (~21'(w2)) : {14'(w5 >> 18), 7'd63})} | (33'd3614080 >>> 2'(a2))); if (((a0[1:1] > w7[0:0]) ? (w0[2] ^ !w7[0]) : (~|w7[0:0]))) w9 = {33{w7[0]}}; end
  logic [39:0] w10; assign w10 = ((({40{(w8[4] & (^w7[0:0]))}} + 40'(w4[31])) >>> w3[24:20]) / 40'd67);
  assign ow0 = w0, ow3 = w3, ow5 = w5, ow8 = w8, ow9 = w9, ow10 = w10;
endmodule
