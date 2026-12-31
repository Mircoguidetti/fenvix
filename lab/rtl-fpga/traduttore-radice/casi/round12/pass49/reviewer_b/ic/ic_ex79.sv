//C clk=2
module ic_ex79(input clk, input signed [32:0] a0, input [15:0] a1, input signed [63:0] a2, input signed [0:0] a3, output [63:0] ow2, output [63:0] ow4, output [0:0] ow5, output [4:0] ow6, output [39:0] ow7, output [69:0] ow10, output [63:0] ow11, output [0:0] ow12);
  logic signed [1:0] w0; assign w0 = (a2[55:54] >> 2);
  logic signed [99:0] w1; always_ff @(posedge clk) w1 <= (a2[59] ? (~{100{(~^a0[27:22])}}) : 100'(w0[0]));
  logic [63:0] w2; always_ff @(posedge clk) w2 <= 64'(a1);
  logic [39:0] w3; assign w3 = ((a2[59:20] << 32) >>> 7'(w2 >> 31));
  logic [63:0] w4; always_ff @(posedge clk) w4 <= ~64'd1;
  logic [0:0] w5; always_ff @(posedge clk) w5 <= (w3[37:22] != {16{1'b1}});
  logic [4:0] w6; always_comb begin w6 = (((5'(w0) & (5'd16 | w1[52:48])) >> a2[19:13]) | (~(-((-(~5'd3)))))); if ((!a1[1] & (a2[5] & !w5[0]))) w6 = (!w5[0] ? 5'($unsigned(w2) >>> 1) : {{a3[0:0], (~1'h0)}, ({2'd2, a0[13:13]} >>> 4)}); end
  logic [39:0] w7; assign w7 = w2[61:22];
  logic signed [31:0] w8; always_comb begin w8 = (32'(w0) | {2'(w5), (30'(a3) + (-(30'(w0))))}); if (a3[0]) w8 = (-((32'd0 | ((w4[37:6] >> 5'(a1 >> 11)) | (~32'(w0)))))); end
  logic [31:0] w9; always_ff @(posedge clk) w9 <= 32'(w5);
  logic [69:0] w10; assign w10 = {70{((|w5[0:0]) ? (a3[0:0] >= {1{1'b1}}) : (a1[1] ? (~&w3[35:32]) : w3[12]))}};
  logic [63:0] w11; always_ff @(posedge clk) w11 <= {26'(w5), 38'd1};
  logic [0:0] w12; always_comb begin w12 = ~w2[39]; if ((w3[13] || w1[8])) w12 = a1[11:11]; end
  assign ow2 = w2, ow4 = w4, ow5 = w5, ow6 = w6, ow7 = w7, ow10 = w10, ow11 = w11, ow12 = w12;
endmodule
