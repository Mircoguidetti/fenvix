//C clk=2
module ic_ex142(input clk, input [6:0] a0, input [63:0] a1, input [6:0] a2, input signed [89:0] a3, output [39:0] ow0, output [0:0] ow3, output [1:0] ow4, output [31:0] ow6, output [39:0] ow8, output [39:0] ow9, output [15:0] ow11, output [1:0] ow12, output [69:0] ow13);
  logic [39:0] w0; assign w0 = (((40'($unsigned(a1) >>> 20) ^ {40{~a2[3]}}) ^ 40'(a2)) >>> a3[22:18]);
  logic [0:0] w1; always_comb begin w1 = !a1[48]; if (~a1[16]) w1 = 1'((a0) >>> 1); end
  logic [69:0] w2; assign w2 = 70'($unsigned(a0) * 1);
  logic signed [0:0] w3; always_comb begin w3 = (a1[48] ^ !a1[62]); if (((~^w1[0:0]) && (w0[31:30] == 2'd0))) w3 = 1'(!a3[64]); end
  logic [1:0] w4; always_comb begin w4 = ({((!a2[3] ? w3[0:0] : 1'd0) | (1'(w0 >> 1) << 0)), 1'(w0 >> 33)} ^ (-({(a0[3:3] >> 0), (1'(w0 >> 12) ^ 1'd0)}))); if (((a0[2] == !w1[0]) ^ (21'(w0 >> 3) >= 21'(w1)))) w4 = ((^a1[3:2]) ? a2[3:2] : w0[24:23]); end
  logic signed [1:0] w5; always_comb begin w5 = ((((w2[19:18] << 1) % 2'd3) & a0[6:5]) % 2'd2); if (w2[23]) w5 = 2'($unsigned(w4) >>> 1); end
  logic signed [31:0] w6; always_ff @(posedge clk) w6 <= 32'(a0);
  logic signed [69:0] w7; assign w7 = a3[83:14];
  logic signed [39:0] w8; always_ff @(posedge clk) w8 <= 40'd1;
  logic signed [39:0] w9; assign w9 = w7[63:24];
  logic [4:0] w10; assign w10 = (w7[40:36] | a3[70:66]);
  logic signed [15:0] w11; assign w11 = 16'd1;
  logic [1:0] w12; assign w12 = w0[5:4];
  logic signed [69:0] w13; always_ff @(posedge clk) w13 <= w7[69:0];
  assign ow0 = w0, ow3 = w3, ow4 = w4, ow6 = w6, ow8 = w8, ow9 = w9, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
