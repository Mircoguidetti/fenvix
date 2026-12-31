//C clk=2
module ic_ex143(input clk, input [0:0] a0, input [89:0] a1, input signed [6:0] a2, input [15:0] a3, output [39:0] ow1, output [7:0] ow2, output [39:0] ow5, output [99:0] ow6);
  logic [0:0] w0; always_comb begin w0 = !a1[84]; if (((a3[3:0] >= 4'd0) || ((a0[0] ? (~a0[0] ^ ~a0[0]) : (a2[1] ? ~a1[54] : a3[10])) ? (~a3[1] & (a2[4:1] != 4'd1)) : ~a0[0]))) w0 = (1'd0 + (~1'($unsigned(a1) >>> 0))); end
  logic signed [39:0] w1; always_ff @(posedge clk) w1 <= ({35'(a2), 5'(a2[2])} - 40'(a3));
  logic signed [7:0] w2; assign w2 = ((8'(a0) | 8'(w0)) ^ (((8'(a0) | a3[12:5]) >>> 3) & {{3{((a3[11:1] > w1[23:13]) != (a3[7:7] != 1'd1))}}, 5'(w0)}));
  logic [32:0] w3; assign w3 = ((-(33'(a3))) | ((a0[0:0] > 1'd0) ? 33'(w2) : w1[39:7]));
  logic [0:0] w4; assign w4 = (~&w1[16:14]);
  logic signed [39:0] w5; always_comb begin w5 = (((40'(a3) + {2'(w4), {38{1'b1}}}) + {(a2[4] ? 34'(w3) : a1[80:47]), (6'(a0) << 5)}) ^ {((-(20'(a0))) | {20{(((a1[55] ^ (10'(a3 >> 6) == {10{1'b1}})) ^ (!a1[47] ^ w2[4])) ~^ w0[0])}}), 20'd1}); if ((a0[0] ^ ~a0[0])) w5 = 40'(w3); end
  logic [99:0] w6; assign w6 = (100'(w2) & 100'(w4));
  assign ow1 = w1, ow2 = w2, ow5 = w5, ow6 = w6;
endmodule
