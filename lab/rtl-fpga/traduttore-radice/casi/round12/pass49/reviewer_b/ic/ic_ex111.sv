//C clk=2
module ic_ex111(input clk, input [32:0] a0, input [6:0] a1, input [7:0] a2, input [6:0] a3, output [63:0] ow1, output [4:0] ow2);
  logic [32:0] w0; always_comb begin w0 = ({((31'(a3) >> a1[5:1]) >> 5), 2'(a3[0])} << 17); if ((a2[3:0] != a3[5:2])) w0 = ((a1[6:4] == 3'd1) ? (33'(a1) & ((33'(a3) | 33'(a2)) / 33'd12)) : {33{(~a2[7] ^ (~a2[5] ? (a1[3:1] < a2[4:2]) : ((4'(a2 >> 3) != 4'd0) ^ (a0[11] | !a1[6]))))}}); end
  logic [63:0] w1; always_comb begin w1 = 64'((a2[3] ^ (((w0[32:10] <= 23'(a2)) ~^ (w0[3] ~^ a0[11])) ? (|a0[19:13]) : ((a0[5] ^ ~w0[8]) || (~a2[7] ^ ~w0[16]))))); if ((~|a0[16:16])) w1 = ((-((-(64'(~a2[2]))))) / 64'd80); end
  logic [4:0] w2; assign w2 = ({3'($unsigned(a1) - 1), w1[6:5]} | ((((|a3[4:4]) ? (w1[16:10] <= a2[7:1]) : ~w0[14]) && !w0[21]) ? ({a0[21:18], 1'(a0 >> 6)} | a0[18:14]) : 5'($signed(a2) * 2)));
  logic [0:0] w3; assign w3 = (w2[3:3] != 1'h0);
  logic signed [15:0] w4; always_ff @(posedge clk) w4 <= ({10'(w2), 6'($unsigned(w0) >>> 3)} << 12);
  assign ow1 = w1, ow2 = w2;
endmodule
