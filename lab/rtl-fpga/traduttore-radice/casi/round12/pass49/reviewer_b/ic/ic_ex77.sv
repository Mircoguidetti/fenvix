//C clk=2
module ic_ex77(input clk, input [6:0] a0, input signed [7:0] a1, input signed [15:0] a2, input [30:0] a3, output [4:0] ow1, output [15:0] ow2, output [69:0] ow4, output [63:0] ow6);
  logic [4:0] w0; always_ff @(posedge clk) w0 <= a0[6:2];
  logic [4:0] w1; assign w1 = a1[6:2];
  logic [15:0] w2; assign w2 = {16{a1[6]}};
  logic signed [4:0] w3; always_comb begin w3 = ((a0[4:0] | {5{(a1[0] ? ((1'(a1 >> 5) == 1'h0) | a0[2]) : (a3[9] ? w2[6] : (a3[16] & (w2[7] == ~w1[2]))))}}) & (~a0[4:0])); if ((((a0[5] != ~a3[14]) || (a2[10] & a3[19])) != (a2[8:4] != 5'd1))) w3 = {5{(2'(w0 >> 3) >= {2{1'b1}})}}; end
  logic [69:0] w4; always_comb begin w4 = {70{(|7'(w2 >> 6))}}; if ((&w0[4:1])) w4 = 70'($signed(a0) - 3); end
  logic [39:0] w5; always_comb begin w5 = 40'(w2); if (a3[10]) w5 = (((((|w4[45:44]) != w3[4]) && (w1[3] == w1[4])) | (w1[2:1] > 2'h2)) ? 40'((a2) - 3) : (~{(31'(w2) ^ 31'(w3)), 9'((((1'(w0 >> 0) <= ~1'd1) | ((~w1[0] == ~w0[3]) ^ (~^w3[3:2]))) || w2[9]))})); end
  logic [63:0] w6; assign w6 = (((-(64'($unsigned(w5) - 1))) >>> 64) - (~{64{!w1[2]}}));
  assign ow1 = w1, ow2 = w2, ow4 = w4, ow6 = w6;
endmodule
