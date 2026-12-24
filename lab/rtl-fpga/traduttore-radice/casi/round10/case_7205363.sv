module Mu1(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
module case_7205363_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p, output logic [5:0] o_v3 [0:3]);
  wire [5:0] u1_y; wire u1_k; Mu1 u1(.c(clk), .x(d), .y(u1_y), .k(u1_k));
  reg [5:0] t2; always @(posedge clk) t2 = (e[4] ? d : u1_y);
  reg [5:0] v3 [0:3], v3_d [0:3]; always_comb begin v3_d = v3; if (t2[2]) v3_d[e[1:0]] = v3_d[e[1:0]] + 1; if ((~sel)) v3_d[u1_y[1:0]] = (u1_y - t2); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v3 <= '{default: 0}; else v3 <= v3_d; assign o_v3 = v3;
  wire [3:0] k4;
  assign k4[2] = en | k4[1];
  assign k4[0] = (~u1_k) & sel;
  assign k4[1] = d[5] | k4[0];
  assign k4[3] = u1_y[2] ^ k4[2];
  reg [5:0] t5; always @(posedge clk) t5 = (t5 | t2);
  reg [5:0] q6 = 6'd0;
  always @(posedge u1_k or negedge rst_n) if (!rst_n) q6 <= 6'd63; else if (u1_k) q6 <= v3[0]; else q6 <= (u1_y ^ 6'd63);
  wire r7 = rst_n | k4[1];
  reg [5:0] q8;
  always_ff @(posedge u1_k iff k4[3]) q8 <= (sel ? d : t2);
  assign o = {u1_y, t2, v3[0], t5, q6, q8}; assign p = {en, sel, u1_k, k4[1], k4[3]};
endmodule

module case_7205363_u2(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg signed [39:0] q0, output reg signed [64:0] q1, output reg signed [7:0] q2, output reg signed [64:0] q3, output reg [31:0] q4, output reg signed [32:0] q5);
  localparam P0 = (6'sd0 + 16'sh144b);
  localparam signed [0:0] P1 = 84;
  localparam signed [1:0] P2 = (86 + (('0 <= 5'hd) === (113 > 3'h4)));
  always @(posedge clk) begin
    q0 <= ($unsigned(16'ha480) || !((P0 <= P1)));
    q1 <= (s8 > signed'(113)) <= a8;
    q2 <= (P1 << '1);
    q3 <= a1 < (P2 || 6'bx1z100);
    q4 <= s1 ? ^((~&({5'('1), 5'(P0)}) > (8'sb0x00111x ^ P0))) : {3{1'((2'h1 - 3'sd0))}};
    q5 <= a8 < byte'((P1 / P0));
  end
endmodule

module case_7205363_u3(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [1:0] q0, output reg [32:0] q1, output reg signed [32:0] q2, output reg [32:0] q3, output reg signed [4:0] q4, output reg signed [64:0] q5); // verilator no_inline_module

  localparam [15:0] P0 = (3'sh2 ? (2'd0 ^ shortint'(6'sh2a)) : 33'sh475feeb);
  localparam P1 = (1'h0 >= {1'(P0), 1'(P0)});
  localparam [39:0] P2 = (P1 || (6'sd0 ~^ $unsigned(P0)));
  always @(posedge clk) begin
    q0 <= (5'd0 & {3'((16'sh26a4 & P2)), 4'(4'h0)});
    q1 <= (33'sh8a137684 != (P1 - 6'h0)) !== s5;
    if (a5 == (+(({4'(2'sh2), 3'(2'sh0)} << 0)) ^ {6'(67), 3'((P2 ? P2 : 33'sh9381527d))})) q2 <= a5; else q2 <= ({2{7'((P2 ? 2'sh0 : P0))}} && 2'h3);
    q3 <= (((P0 === P0) % {1'(3'h3), 8'(P2)}) >= 5'sh12);
    if (((((16'h8d61 == 5'sd0) ^ (P0 * P2)) ? (P0 | $signed(P1)) : (~&(33'sh1d91b2685) != 111)) > ({3{6'(5'h1c)}} < 5'hc))) q4 <= s3; else q4 <= P1;
    q5 <= $signed((P0 == (('1 < P2) ~^ 32'hab4ff4ab))) - s5;
  end
endmodule

module case_7205363(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [519:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [4:0] w0_p;
  case_7205363_u0 u0(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus0[4:4] ^ {d, e}), .sel(bus0[20:20]), .d(bus0[9:4]), .e(bus0[5:0] ^ {d, e}), .o(w0_o), .p(w0_p), .o_v3());
  wire [64:0] bus1 = {w0_o, w0_p, bus0};
  wire [35:0] w1_o;
  wire [4:0] w1_p;
  case_7205363_u0 u1(.clk(clk), .clk2(gate), .rst_n(late[1]), .en(bus1[33:33]), .sel(bus1[26:26]), .d(bus1[53:48] ^ {d, e}), .e(bus1[52:47]), .o(w1_o), .p(w1_p), .o_v3());
  wire [105:0] bus2 = {w1_o, w1_p, bus1};
  wire [39:0] w2_q0;
  wire [64:0] w2_q1;
  wire [7:0] w2_q2;
  wire [64:0] w2_q3;
  wire [31:0] w2_q4;
  wire [32:0] w2_q5;
  case_7205363_u2 u2(.clk(gate), .a1(bus2[54:54]), .a3(bus2[11:9]), .a5(bus2[38:34]), .a8(bus2[43:36] ^ {d, e}), .a33(bus2[101:69]), .s1(bus2[84:84]), .s3(bus2[5:3]), .s5(bus2[69:65] ^ {d, e}), .s8(bus2[69:62] ^ {d, e}), .s33(bus2[86:54]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  wire [348:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
  wire [1:0] w3_q0;
  wire [32:0] w3_q1;
  wire [32:0] w3_q2;
  wire [32:0] w3_q3;
  wire [4:0] w3_q4;
  wire [64:0] w3_q5;
  case_7205363_u3 u3(.clk(gate), .a1(bus3[319:319] ^ {d, e}), .a3(bus3[79:77]), .a5(bus3[291:287]), .a8(bus3[28:21]), .a33(bus3[296:264]), .s1(bus3[163:163] ^ {d, e}), .s3(bus3[119:117]), .s5(bus3[106:102] ^ {d, e}), .s8(bus3[32:25]), .s33(bus3[195:163]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2), .q3(w3_q3), .q4(w3_q4), .q5(w3_q5));
  wire some3 = w3_q0[0];
  assign o = {w3_q0, w3_q1, w3_q2, w3_q3, w3_q4, w3_q5, bus3};
endmodule
