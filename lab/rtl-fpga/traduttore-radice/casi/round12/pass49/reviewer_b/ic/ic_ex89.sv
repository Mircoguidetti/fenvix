//C clk=2
module ic_ex89(input clk, input signed [62:0] a0, input [7:0] a1, input [0:0] a2, input [127:0] a3, output [15:0] ow2, output [31:0] ow4);
  logic [32:0] w0; always_ff @(posedge clk) w0 <= (33'($unsigned(a1) + 3) % 33'd60);
  logic [0:0] w1; always_comb begin w1 = (~|7'(w0 >> 23)); if (~a2[0]) w1 = (1'($unsigned(a2) * 0) | ((((|a2[0:0]) ? a0[34] : !a2[0]) ? (-(a2[0:0])) : 1'd1) - a2[0:0])); end
  logic [15:0] w2; assign w2 = 16'($signed(a3) + 3);
  logic signed [39:0] w3; assign w3 = {40{a1[7]}};
  logic signed [31:0] w4; assign w4 = (~(~({32{(((~|a1[5:1]) != (!w3[3] || (a3[87:1] != 87'd1))) || (!a3[26] | a0[4]))}} % 32'd31)));
  assign ow2 = w2, ow4 = w4;
endmodule
