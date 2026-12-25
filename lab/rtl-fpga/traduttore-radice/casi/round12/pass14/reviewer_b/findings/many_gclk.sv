//C clk=2
module c736000000_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000000_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000000(input clk, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [9:0] z, output [3:0] y);
  wire g1;
  reg [1:0] d1;
  wire g2;
  wire g3;
  wire [1:0] q4;
  reg [1:0] q5; reg e5;
  wire [1:0] q6;
  c736000000_ff #(.W(2)) f6(.ck(g2), .rn(rst_n), .en(s[0]), .d(q4 ^ q5), .q(q6));
  c736000000_icg i3(.ck(clk), .en(s[0]), .te(s[3]), .g(g3));
  assign g2 = s[3] ? clk : clk;
  assign g1 = d1[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  always @(posedge g3) begin e5 <= s[0]; q5 <= e5 ? q4 : b; end
  c736000000_ff #(.W(2)) f4(.ck(clk), .rn(rst_n), .en(1'b1), .d(b ^ a), .q(q4));
  assign z = {a, b, q4, q5, q6}; assign y = {s[0], s[1], s[2], e5};
endmodule

//C clk=2
module c736000001_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000001_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000001(input clk, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [9:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg t2 = 0;
  wire g3;
  reg t3 = 0;
  wire g4;
  reg [2:0] d4;
  reg [1:0] q5; reg e5;
  reg [1:0] q6 [0:1];
  wire [1:0] v6 = q6[s[2]] + b;
  reg [1:0] q7;
  always @(posedge g2 or negedge rst_n) if (!rst_n) d4 <= 0; else d4 <= d4 + 1;
  assign g4 = d4[0];
  assign g1 = clk & s[2];
  assign g3 = t3;
  always @(posedge g1) t2 <= ~t2 ^ s[0];
  always @(negedge g2) t3 <= ~t3 ^ s[0];
  always @(posedge g1) begin e5 <= s[1]; q5 <= e5 ? a : a; end
  assign g2 = t2;
  always_latch if (g1) q7 = b;
  always @(posedge g1) begin q6[s[0]] <= a; if (s[1]) q6[1] <= q6[0]; end
  assign z = {a, b, q5, v6, q7}; assign y = {s[0], s[1], s[2], e5};
endmodule

//C clk=2,ck2=6@1
module c736000003_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000003_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000003(input clk, input ck2, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [55:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire [7:0] q3;
  reg [7:0] q4 [0:1];
  wire [7:0] v4 = q4[s[2]] + q3;
  wire [7:0] q5;
  reg [7:0] q6;
  wire [7:0] q7;
  c736000003_icg i2(.ck(clk), .en(s[0]), .te(s[3]), .g(g2));
  always_latch if (s[2]) q6 = b;
  always @(posedge g2) begin q4[s[0]] <= q3; if (s[1]) q4[1] <= q4[0]; end
  c736000003_ff #(.W(8)) f3(.ck(clk), .rn(rst_n), .en(s[2]), .d(b ^ a), .q(q3));
  c736000003_ff #(.W(8)) f5(.ck(ck2), .rn(rst_n), .en(s[0]), .d(a ^ v4), .q(q5));
  assign g1 = s[3] ? ck2 : ck2;
  c736000003_ff #(.W(8)) f7(.ck(g1), .rn(rst_n), .en(s[1]), .d(b ^ q5), .q(q7));
  assign z = {a, b, q3, v4, q5, q6, q7}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000004_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000004_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000004(input clk, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [197:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g2;
  wire [32:0] q4;
  wire [32:0] q5;
  wire [32:0] q6;
  reg [32:0] q7; reg e7;
  c736000004_ff #(.W(33)) f4(.ck(cv[1]), .rn(rst_n), .en(1'b1), .d(a ^ b), .q(q4));
  c736000004_icg i1(.ck(clk), .en(s[0]), .te(s[3]), .g(cv[0]));
  c736000004_icg i3(.ck(clk), .en(s[2]), .te(1'b0), .g(cv[1]));
  c736000004_ff #(.W(33)) f5(.ck(clk), .rn(rst_n), .en(1'b1), .d(a ^ b), .q(q5));
  assign g2 = ~clk;
  always @(posedge cv[1]) begin e7 <= s[0]; q7 <= e7 ? a : b; end
  c736000004_ff #(.W(33)) f6(.ck(cv[1]), .rn(rst_n), .en(1'b1), .d(q4 ^ q4), .q(q6));
  assign z = {a, b, q4, q5, q6, q7}; assign y = {s[0], s[1], s[2], e7};
endmodule

//C clk=2
module c736000005_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000005_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000005(input clk, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [9:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  wire g3;
  reg [1:0] d4;
  reg [1:0] q6 [0:1];
  wire [1:0] v6 = q6[s[2]] + a;
  reg [1:0] q7;
  wire [1:0] q8;
  always @(posedge g1) begin q6[s[0]] <= b; if (s[1]) q6[1] <= q6[0]; end
  assign g3 = ~g1;
  c736000005_ff #(.W(2)) f8(.ck(cv[2]), .rn(rst_n), .en(s[1]), .d(v6 ^ q7), .q(q8));
  always @(posedge cv[0] or negedge rst_n) if (!rst_n) d4 <= 0; else d4 <= d4 + 1;
  assign cv[1] = d4[1];
  c736000005_icg i5(.ck(clk), .en(s[0]), .te(1'b0), .g(cv[2]));
  assign g1 = clk & s[0];
  c736000005_icg i2(.ck(clk), .en(s[0]), .te(1'b0), .g(cv[0]));
  always_latch if (g1) q7 = a;
  assign z = {a, b, v6, q7, q8}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=10@3
module c736000006_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000006_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000006(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [279:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  reg [1:0] y2;
  reg [2:0] d3;
  wire g4;
  reg t4 = 0;
  wire [69:0] q5;
  wire [69:0] q6;
  assign cv[2] = d3[1];
  always @(posedge cv[0]) t4 <= ~t4 ^ s[0];
  c736000006_ff #(.W(70)) f5(.ck(ck2), .rn(rst_n), .en(s[1]), .d(b ^ a), .q(q5));
  c736000006_icg i1(.ck(clk), .en(s[2]), .te(1'b0), .g(cv[0]));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  assign g4 = t4;
  c736000006_ff #(.W(70)) f6(.ck(g4), .rn(cv[1]), .en(s[0]), .d(b ^ q5), .q(q6));
  always @(posedge cv[0] or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  assign cv[1] = y2[1];
  assign z = {a, b, q5, q6}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000008_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000008_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000008(input clk, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [131:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [1:0] d2;
  wire g3;
  wire [32:0] q4;
  reg [32:0] q5;
  c736000008_ff #(.W(33)) f4(.ck(clk), .rn(rst_n), .en(1'b1), .d(a ^ b), .q(q4));
  assign g1 = clk & s[2];
  always @(posedge g1 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always_latch if (s[1]) q5 = q4;
  c736000008_icg i3(.ck(clk), .en(s[1]), .te(1'b0), .g(g3));
  assign g2 = d2[0];
  assign z = {a, b, q4, q5}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=2
module c736000010_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000010_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000010(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [279:0] z, output [3:0] y);
  wire g1;
  reg [2:0] d1;
  wire g2;
  wire [69:0] q3;
  reg [69:0] q4 [0:1];
  wire [69:0] v4 = q4[s[2]] + a;
  always @(posedge g2) begin q4[s[0]] <= b; if (s[1]) q4[1] <= q4[0]; end
  c736000010_ff #(.W(70)) f3(.ck(g2), .rn(rst_n), .en(s[1]), .d(b ^ a), .q(q3));
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  assign g2 = clk & s[2];
  assign g1 = d1[0];
  assign z = {a, b, q3, v4}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=4
module c736000011_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000011_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000011(input clk, input ck2, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [197:0] z, output [3:0] y);
  wire g1;
  reg t1 = 0;
  wire g2;
  wire [32:0] q3;
  wire [32:0] q4;
  reg [32:0] q5;
  reg [32:0] q6; reg e6;
  c736000011_ff #(.W(33)) f3(.ck(g1), .rn(rst_n), .en(s[1]), .d(a ^ b), .q(q3));
  always @(posedge clk) begin e6 <= s[2]; q6 <= e6 ? q3 : b; end
  always @(negedge ck2) t1 <= ~t1 ^ s[0];
  c736000011_ff #(.W(33)) f4(.ck(clk), .rn(rst_n), .en(s[0]), .d(q3 ^ b), .q(q4));
  assign g1 = t1;
  always_latch if (s[0]) q5 = q4;
  assign g2 = s[3] ? ck2 : clk;
  assign z = {a, b, q3, q4, q5, q6}; assign y = {s[0], s[1], s[2], e6};
endmodule

//C clk=2
module c736000012_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000012_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000012(input clk, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [63:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [1:0] d2;
  wire [7:0] q3;
  wire [7:0] q4;
  reg [7:0] q5;
  wire [7:0] q6;
  reg [7:0] q7 [0:1];
  wire [7:0] v7 = q7[s[2]] + q6;
  reg [7:0] q8 [0:1];
  wire [7:0] v8 = q8[s[2]] + a;
  c736000012_ff #(.W(8)) f6(.ck(g2), .rn(rst_n), .en(s[1]), .d(q3 ^ q5), .q(q6));
  always_latch if (g2) q5 = a;
  assign g2 = d2[1];
  always @(posedge g2) begin q8[s[0]] <= a; if (s[1]) q8[1] <= q8[0]; end
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always @(posedge g1) begin q7[s[0]] <= q3; if (s[1]) q7[1] <= q7[0]; end
  c736000012_ff #(.W(8)) f4(.ck(g2), .rn(rst_n), .en(s[2]), .d(q3 ^ q3), .q(q4));
  assign g1 = clk & s[1];
  c736000012_ff #(.W(8)) f3(.ck(g1), .rn(rst_n), .en(s[2]), .d(b ^ a), .q(q3));
  assign z = {a, b, q3, q4, q5, q6, v7, v8}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=10@3
module c736000014_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000014_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000014(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [419:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [2:0] d2;
  wire g3;
  wire g4;
  wire g5;
  reg [2:0] d5;
  wire [69:0] q6;
  reg [69:0] q7; reg e7;
  reg [69:0] q8 [0:1];
  wire [69:0] v8 = q8[s[2]] + b;
  wire [69:0] q9;
  assign g3 = clk & s[0];
  assign g2 = d2[0];
  c736000014_ff #(.W(70)) f6(.ck(g1), .rn(rst_n), .en(s[0]), .d(a ^ a), .q(q6));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d5 <= 0; else d5 <= d5 + 1;
  c736000014_ff #(.W(70)) f9(.ck(g1), .rn(rst_n), .en(s[1]), .d(v8 ^ b), .q(q9));
  c736000014_icg i1(.ck(ck2), .en(s[0]), .te(s[3]), .g(g1));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  c736000014_icg i4(.ck(g2), .en(s[1]), .te(s[3]), .g(g4));
  always @(posedge g2) begin e7 <= s[2]; q7 <= e7 ? q6 : a; end
  assign g5 = d5[0];
  always @(posedge g5) begin q8[s[0]] <= a; if (s[1]) q8[1] <= q8[0]; end
  assign z = {a, b, q6, q7, v8, q9}; assign y = {s[0], s[1], s[2], e7};
endmodule

//C clk=2,ck2=2
module c736000015_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000015_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000015(input clk, input ck2, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [11:0] z, output [3:0] y);
  wire g1;
  reg [2:0] d1;
  wire g2;
  reg [1:0] y2;
  wire g3;
  reg t3 = 0;
  wire g4;
  wire g5;
  wire [1:0] q6;
  reg [1:0] q7 [0:1];
  wire [1:0] v7 = q7[s[2]] + a;
  reg [1:0] q8;
  wire [1:0] q9;
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  assign g3 = t3;
  always_latch if (s[1]) q8 = q6;
  always @(posedge clk) t3 <= ~t3 ^ s[2];
  assign g2 = y2[1];
  c736000015_icg i4(.ck(ck2), .en(s[1]), .te(s[3]), .g(g4));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  always @(posedge ck2) begin q7[s[0]] <= b; if (s[1]) q7[1] <= q7[0]; end
  c736000015_ff #(.W(2)) f6(.ck(g1), .rn(rst_n), .en(1'b1), .d(b ^ b), .q(q6));
  assign g1 = d1[0];
  c736000015_ff #(.W(2)) f9(.ck(g4), .rn(g2), .en(s[2]), .d(q8 ^ a), .q(q9));
  c736000015_icg i5(.ck(clk), .en(s[1]), .te(1'b0), .g(g5));
  assign z = {a, b, q6, v7, q8, q9}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=6@1
module c736000016_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000016_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000016(input clk, input ck2, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [7:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  wire [1:0] q4;
  wire [1:0] q5;
  c736000016_icg i2(.ck(clk), .en(s[1]), .te(s[3]), .g(g2));
  c736000016_icg i3(.ck(g2), .en(s[0]), .te(1'b0), .g(g3));
  c736000016_ff #(.W(2)) f4(.ck(clk), .rn(rst_n), .en(s[0]), .d(b ^ b), .q(q4));
  assign g1 = ~clk;
  c736000016_ff #(.W(2)) f5(.ck(g3), .rn(rst_n), .en(1'b1), .d(a ^ a), .q(q5));
  assign z = {a, b, q4, q5}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=6@1
module c736000017_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000017_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000017(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [349:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [1:0] y2;
  wire g3;
  wire g4;
  reg [69:0] q5 [0:1];
  wire [69:0] v5 = q5[s[2]] + b;
  reg [69:0] q6; reg e6;
  reg [69:0] q7;
  assign g2 = y2[1];
  always @(posedge g3) begin e6 <= s[1]; q6 <= e6 ? a : a; end
  always @(posedge g4) begin q5[s[0]] <= b; if (s[1]) q5[1] <= q5[0]; end
  assign g3 = ~g1;
  always @(posedge clk or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  assign g4 = ck2 & s[0];
  always_latch if (g1) q7 = a;
  c736000017_icg i1(.ck(clk), .en(s[2]), .te(1'b0), .g(g1));
  assign z = {a, b, v5, q6, q7}; assign y = {s[0], s[1], s[2], e6};
endmodule

//C clk=2,ck2=10@3
module c736000018_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000018_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000018(input clk, input ck2, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [4:0] z, output [3:0] y);
  wire g1;
  wire g2;
  struct packed {logic v; logic [0:0] d;} q3;
  reg [0:0] q4; reg e4;
  wire [0:0] q5;
  always @(posedge g1) begin e4 <= s[2]; q4 <= e4 ? a : b; end
  c736000018_icg i2(.ck(g1), .en(s[0]), .te(s[3]), .g(g2));
  c736000018_ff #(.W(1)) f5(.ck(g2), .rn(rst_n), .en(s[2]), .d(q3.d ^ q3.d), .q(q5));
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) q3 <= '0; else begin q3.v <= s[2]; if (q3.v) q3.d <= b; end
  c736000018_icg i1(.ck(ck2), .en(s[2]), .te(1'b0), .g(g1));
  assign z = {a, b, q3.d, q4, q5}; assign y = {s[1], s[2], q3.v, e4};
endmodule

//C clk=2,ck2=2
module c736000020_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000020_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000020(input clk, input ck2, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [7:0] z, output [3:0] y);
  wire g1;
  reg [1:0] d1;
  wire g2;
  reg t2 = 0;
  wire g3;
  wire g4;
  reg [1:0] y4;
  wire [1:0] q5;
  wire [1:0] q6;
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  assign g3 = s[3] ? g2 : g2;
  c736000020_ff #(.W(2)) f5(.ck(clk), .rn(g4), .en(s[2]), .d(a ^ a), .q(q5));
  assign g2 = t2;
  assign g4 = y4[1];
  assign g1 = d1[1];
  c736000020_ff #(.W(2)) f6(.ck(g3), .rn(rst_n), .en(s[1]), .d(a ^ b), .q(q6));
  always @(posedge ck2) t2 <= ~t2 ^ s[0];
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y4 <= 0; else y4 <= {y4[0], 1'b1};
  assign z = {a, b, q5, q6}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000021_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000021_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000021(input clk, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [6:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  reg [1:0] d1;
  wire g2;
  wire g3;
  reg [1:0] y3;
  reg [0:0] q4; reg e4;
  reg [0:0] q5;
  wire [0:0] q6;
  wire [0:0] q7;
  wire [0:0] q8;
  assign cv[0] = d1[0];
  always @(posedge cv[0] or negedge rst_n) if (!rst_n) y3 <= 0; else y3 <= {y3[0], 1'b1};
  always @(posedge g2) begin e4 <= s[0]; q4 <= e4 ? a : b; end
  c736000021_icg i2(.ck(clk), .en(s[2]), .te(1'b0), .g(g2));
  always_latch if (cv[0]) q5 = a;
  c736000021_ff #(.W(1)) f8(.ck(clk), .rn(rst_n), .en(1'b1), .d(q6 ^ b), .q(q8));
  assign g3 = y3[1];
  c736000021_ff #(.W(1)) f7(.ck(clk), .rn(g3), .en(1'b1), .d(q5 ^ b), .q(q7));
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  c736000021_ff #(.W(1)) f6(.ck(cv[0]), .rn(rst_n), .en(1'b1), .d(b ^ a), .q(q6));
  assign z = {a, b, q4, q5, q6, q7, q8}; assign y = {s[0], s[1], s[2], e4};
endmodule

//C clk=2,ck2=2
module c736000023_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000023_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000023(input clk, input ck2, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [5:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg t2 = 0;
  wire g3;
  wire g4;
  wire g5;
  wire [0:0] q6;
  wire [0:0] q7;
  struct packed {logic v; logic [0:0] d;} q8;
  reg [0:0] q9; reg e9;
  always_ff @(negedge g3 or negedge rst_n) if (!rst_n) q8 <= '0; else begin q8.v <= s[0]; if (q8.v) q8.d <= a; end
  assign g5 = s[3] ? g4 : g3;
  always @(posedge g2) begin e9 <= s[0]; q9 <= e9 ? b : b; end
  c736000023_ff #(.W(1)) f7(.ck(g3), .rn(rst_n), .en(s[0]), .d(q6 ^ b), .q(q7));
  c736000023_ff #(.W(1)) f6(.ck(clk), .rn(rst_n), .en(s[1]), .d(a ^ a), .q(q6));
  assign g1 = s[3] ? ck2 : clk;
  assign g4 = s[3] ? g1 : g2;
  assign g2 = t2;
  always @(posedge clk) t2 <= ~t2 ^ s[2];
  assign g3 = ~clk;
  assign z = {a, b, q6, q7, q8.d, q9}; assign y = {s[1], s[2], q8.v, e9};
endmodule

//C clk=2,ck2=10@3
module c736000024_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000024_icg(input ck, input en, input te, output g); logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1]; endmodule
module c736000024(input clk, input ck2, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [7:0] z, output [3:0] y);
  wire g1;
  reg t1 = 0;
  wire g2;
  reg [2:0] d2;
  reg [0:0] q3;
  wire [0:0] q4;
  wire [0:0] q5;
  reg [0:0] q6 [0:1];
  wire [0:0] v6 = q6[s[2]] + q5;
  wire [0:0] q7;
  reg [0:0] q8;
  always @(posedge g1) begin q6[s[0]] <= b; if (s[1]) q6[1] <= q6[0]; end
  always @(negedge ck2) t1 <= ~t1 ^ s[0];
  c736000024_ff #(.W(1)) f7(.ck(g2), .rn(rst_n), .en(1'b1), .d(q4 ^ v6), .q(q7));
  always_latch if (s[0]) q8 = q4;
  assign g2 = d2[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always_latch if (clk) q3 = a;
  c736000024_ff #(.W(1)) f4(.ck(g2), .rn(rst_n), .en(s[1]), .d(b ^ q3), .q(q4));
  c736000024_ff #(.W(1)) f5(.ck(ck2), .rn(rst_n), .en(s[0]), .d(q4 ^ q3), .q(q5));
  assign g1 = t1;
  assign z = {a, b, q3, q4, q5, v6, q7, q8}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=10@3
module c736000026_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000026_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000026(input clk, input ck2, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [7:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [2:0] d2;
  wire g3;
  reg [1:0] y3;
  reg [0:0] q4;
  wire [0:0] q5;
  reg [0:0] q6;
  struct packed {logic v; logic [0:0] d;} q7;
  wire [0:0] q8;
  reg [0:0] q9; reg e9;
  c736000026_ff #(.W(1)) f5(.ck(g1), .rn(g3), .en(1'b1), .d(q4 ^ b), .q(q5));
  assign g2 = d2[0];
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  assign g3 = y3[1];
  always_ff @(negedge g1 or negedge rst_n) if (!rst_n) q7 <= '0; else begin q7.v <= s[0]; if (q7.v) q7.d <= q4; end
  always_latch if (g1) q6 = b;
  always_latch if (ck2) q4 = b;
  always @(posedge g1) begin e9 <= s[2]; q9 <= e9 ? q8 : b; end
  always @(posedge clk or negedge rst_n) if (!rst_n) y3 <= 0; else y3 <= {y3[0], 1'b1};
  c736000026_ff #(.W(1)) f8(.ck(ck2), .rn(g3), .en(s[2]), .d(b ^ b), .q(q8));
  assign g1 = s[3] ? clk : ck2;
  assign z = {a, b, q4, q5, q6, q7.d, q8, q9}; assign y = {s[1], s[2], q7.v, e9};
endmodule

//C clk=2,ck2=2
module c736000027_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000027_icg(input ck, input en, input te, output g); logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1]; endmodule
module c736000027(input clk, input ck2, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [263:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  reg [2:0] d1;
  wire g2;
  reg [32:0] q3 [0:1];
  wire [32:0] v3 = q3[s[2]] + a;
  wire [32:0] q4;
  wire [32:0] q5;
  wire [32:0] q6;
  reg [32:0] q7;
  wire [32:0] q8;
  assign g1 = d1[1];
  c736000027_ff #(.W(33)) f8(.ck(ck2), .rn(rst_n), .en(s[1]), .d(q7 ^ q7), .q(q8));
  always_latch if (s[1]) q7 = q6;
  assign g2 = s[3] ? g1 : ck2;
  c736000027_ff #(.W(33)) f5(.ck(g2), .rn(rst_n), .en(s[1]), .d(b ^ a), .q(q5));
  c736000027_ff #(.W(33)) f6(.ck(clk), .rn(rst_n), .en(s[1]), .d(b ^ b), .q(q6));
  c736000027_ff #(.W(33)) f4(.ck(g2), .rn(rst_n), .en(1'b1), .d(a ^ a), .q(q4));
  always @(posedge g2) begin q3[s[0]] <= b; if (s[1]) q3[1] <= q3[0]; end
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  assign z = {a, b, v3, q4, q5, q6, q7, q8}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=10@3
module c736000028_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000028_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000028(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [419:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g3;
  struct packed {logic v; logic [69:0] d;} q4;
  reg [69:0] q5;
  wire [69:0] q6;
  wire [69:0] q7;
  always_ff @(negedge ck2 or negedge rst_n) if (!rst_n) q4 <= '0; else begin q4.v <= s[1]; if (q4.v) q4.d <= b; end
  always_latch if (q4.v) q5 = b;
  c736000028_icg i1(.ck(clk), .en(s[0]), .te(s[3]), .g(cv[0]));
  assign g3 = clk & s[1];
  c736000028_ff #(.W(70)) f6(.ck(clk), .rn(rst_n), .en(q4.v), .d(b ^ q5), .q(q6));
  c736000028_ff #(.W(70)) f7(.ck(clk), .rn(rst_n), .en(1'b1), .d(b ^ q5), .q(q7));
  c736000028_icg i2(.ck(ck2), .en(s[0]), .te(1'b0), .g(cv[1]));
  assign z = {a, b, q4.d, q5, q6, q7}; assign y = {s[0], s[1], s[2], q4.v};
endmodule

//C clk=2
module c736000029_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000029_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000029(input clk, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [39:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  reg [1:0] d3;
  wire g4;
  wire [7:0] q5;
  reg [7:0] q6 [0:1];
  wire [7:0] v6 = q6[s[2]] + b;
  wire [7:0] q7;
  c736000029_icg i4(.ck(g1), .en(s[2]), .te(s[3]), .g(g4));
  assign g1 = ~clk;
  assign g3 = d3[0];
  c736000029_ff #(.W(8)) f5(.ck(g2), .rn(rst_n), .en(s[1]), .d(b ^ b), .q(q5));
  always @(posedge clk) begin q6[s[0]] <= q5; if (s[1]) q6[1] <= q6[0]; end
  always @(posedge clk or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  c736000029_icg i2(.ck(g1), .en(s[1]), .te(s[3]), .g(g2));
  c736000029_ff #(.W(8)) f7(.ck(g4), .rn(rst_n), .en(1'b1), .d(q5 ^ a), .q(q7));
  assign z = {a, b, q5, v6, q7}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000030_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000030_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000030(input clk, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [419:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  wire g4;
  reg t4 = 0;
  wire g5;
  reg [1:0] y5;
  wire [69:0] q6;
  reg [69:0] q7; reg e7;
  reg [69:0] q8; reg e8;
  struct packed {logic v; logic [69:0] d;} q9;
  assign g5 = y5[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) y5 <= 0; else y5 <= {y5[0], 1'b1};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q9 <= '0; else begin q9.v <= e8; if (q9.v) q9.d <= a; end
  always @(posedge g4) begin e8 <= s[1]; q8 <= e8 ? a : b; end
  c736000030_ff #(.W(70)) f6(.ck(g2), .rn(g5), .en(1'b1), .d(a ^ b), .q(q6));
  assign g4 = t4;
  always @(negedge clk) t4 <= ~t4 ^ s[2];
  assign g2 = g1 & s[0];
  assign g1 = clk & s[0];
  c736000030_icg i3(.ck(clk), .en(s[2]), .te(1'b0), .g(g3));
  always @(posedge g1) begin e7 <= s[2]; q7 <= e7 ? b : b; end
  assign z = {a, b, q6, q7, q8, q9.d}; assign y = {s[2], e7, e8, q9.v};
endmodule

//C clk=2,ck2=4
module c736000031_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000031_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000031(input clk, input ck2, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [489:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  reg [2:0] d3;
  wire g4;
  wire g5;
  reg [2:0] d5;
  wire [69:0] q6;
  reg [69:0] q7;
  struct packed {logic v; logic [69:0] d;} q8;
  wire [69:0] q9;
  struct packed {logic v; logic [69:0] d;} q10;
  always_ff @(posedge g4 or negedge rst_n) if (!rst_n) q10 <= '0; else begin q10.v <= s[2]; if (q10.v) q10.d <= q8.d; end
  always_ff @(posedge g3 or negedge rst_n) if (!rst_n) q8 <= '0; else begin q8.v <= s[2]; if (q8.v) q8.d <= q6; end
  c736000031_icg i1(.ck(ck2), .en(s[1]), .te(s[3]), .g(g1));
  c736000031_icg i2(.ck(ck2), .en(s[0]), .te(s[3]), .g(g2));
  always_latch if (clk) q7 = b;
  c736000031_ff #(.W(70)) f6(.ck(clk), .rn(rst_n), .en(s[2]), .d(b ^ b), .q(q6));
  assign g5 = d5[0];
  c736000031_icg i4(.ck(g2), .en(s[1]), .te(1'b0), .g(g4));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  c736000031_ff #(.W(70)) f9(.ck(g2), .rn(rst_n), .en(1'b1), .d(q8.d ^ a), .q(q9));
  assign g3 = d3[0];
  always @(posedge clk or negedge rst_n) if (!rst_n) d5 <= 0; else d5 <= d5 + 1;
  assign z = {a, b, q6, q7, q8.d, q9, q10.d}; assign y = {s[1], s[2], q8.v, q10.v};
endmodule

//C clk=2,ck2=6@1
module c736000032_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000032_icg(input ck, input en, input te, output g); logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1]; endmodule
module c736000032(input clk, input ck2, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [15:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  reg [1:0] y1;
  wire g2;
  reg t2 = 0;
  reg [2:0] d3;
  wire [1:0] q5;
  wire [1:0] q6;
  struct packed {logic v; logic [1:0] d;} q7;
  wire [1:0] q8;
  reg [1:0] q9 [0:1];
  wire [1:0] v9 = q9[s[2]] + q7.d;
  reg [1:0] q10; reg e10;
  assign g2 = t2;
  assign cv[0] = d3[1];
  c736000032_ff #(.W(2)) f6(.ck(clk), .rn(rst_n), .en(s[0]), .d(a ^ a), .q(q6));
  c736000032_icg i4(.ck(cv[0]), .en(s[0]), .te(s[3]), .g(cv[1]));
  always @(negedge clk) t2 <= ~t2 ^ s[2];
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y1 <= 0; else y1 <= {y1[0], 1'b1};
  always @(posedge g2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  always @(posedge clk) begin e10 <= s[2]; q10 <= e10 ? a : a; end
  c736000032_ff #(.W(2)) f5(.ck(g2), .rn(rst_n), .en(s[1]), .d(a ^ b), .q(q5));
  assign g1 = y1[1];
  c736000032_ff #(.W(2)) f8(.ck(clk), .rn(g1), .en(1'b1), .d(b ^ q5), .q(q8));
  always @(posedge cv[0]) begin q9[s[0]] <= q5; if (s[1]) q9[1] <= q9[0]; end
  always_ff @(posedge g2 or negedge g1) if (!g1) q7 <= '0; else begin q7.v <= s[0]; if (q7.v) q7.d <= q6; end
  assign z = {a, b, q5, q6, q7.d, q8, v9, q10}; assign y = {s[1], s[2], q7.v, e10};
endmodule

//C clk=2
module c736000033_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000033_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000033(input clk, input rst_n, input [1:0] a, input [1:0] b, input [3:0] s, output [13:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire [1:0] q3;
  reg [1:0] q4 [0:1];
  wire [1:0] v4 = q4[s[2]] + a;
  reg [1:0] q5; reg e5;
  wire [1:0] q6;
  wire [1:0] q7;
  c736000033_ff #(.W(2)) f6(.ck(g1), .rn(rst_n), .en(s[2]), .d(q5 ^ a), .q(q6));
  always @(posedge g1) begin e5 <= s[0]; q5 <= e5 ? b : q3; end
  c736000033_icg i1(.ck(clk), .en(s[0]), .te(1'b0), .g(g1));
  c736000033_ff #(.W(2)) f3(.ck(g2), .rn(rst_n), .en(s[2]), .d(a ^ a), .q(q3));
  always @(posedge g2) begin q4[s[0]] <= b; if (s[1]) q4[1] <= q4[0]; end
  assign g2 = s[3] ? clk : clk;
  c736000033_ff #(.W(2)) f7(.ck(g2), .rn(rst_n), .en(s[0]), .d(q5 ^ a), .q(q7));
  assign z = {a, b, q3, v4, q5, q6, q7}; assign y = {s[0], s[1], s[2], e5};
endmodule

//C clk=2
module c736000034_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000034_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000034(input clk, input rst_n, input [2:0] a, input [2:0] b, input [3:0] s, output [11:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [2:0] d2;
  wire g3;
  reg [1:0] y3;
  reg [2:0] q4 [0:1];
  wire [2:0] v4 = q4[s[2]] + a;
  struct packed {logic v; logic [2:0] d;} q5;
  always @(posedge g2) begin q4[s[0]] <= b; if (s[1]) q4[1] <= q4[0]; end
  always @(posedge g1 or negedge rst_n) if (!rst_n) y3 <= 0; else y3 <= {y3[0], 1'b1};
  assign g3 = y3[1];
  always_ff @(posedge g2 or negedge g3) if (!g3) q5 <= '0; else begin q5.v <= s[1]; if (q5.v) q5.d <= b; end
  assign g2 = d2[0];
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  assign g1 = ~clk;
  assign z = {a, b, v4, q5.d}; assign y = {s[0], s[1], s[2], q5.v};
endmodule

//C clk=2,ck2=4
module c736000035_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000035_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000035(input clk, input ck2, input rst_n, input [2:0] a, input [2:0] b, input [3:0] s, output [11:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [1:0] y2;
  wire g3;
  reg [2:0] q4; reg e4;
  wire [2:0] q5;
  assign g2 = y2[1];
  assign g1 = clk & s[2];
  always @(posedge ck2) begin e4 <= s[2]; q4 <= e4 ? b : b; end
  c736000035_ff #(.W(3)) f5(.ck(ck2), .rn(rst_n), .en(1'b1), .d(q4 ^ a), .q(q5));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  c736000035_icg i3(.ck(ck2), .en(s[1]), .te(s[3]), .g(g3));
  assign z = {a, b, q4, q5}; assign y = {s[0], s[1], s[2], e4};
endmodule

//C clk=2
module c736000038_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000038_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000038(input clk, input rst_n, input [2:0] a, input [2:0] b, input [3:0] s, output [11:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [1:0] d2;
  wire [2:0] q3;
  wire [2:0] q4;
  c736000038_icg i1(.ck(clk), .en(s[1]), .te(s[3]), .g(g1));
  always @(posedge g1 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  c736000038_ff #(.W(3)) f3(.ck(g2), .rn(rst_n), .en(s[1]), .d(a ^ a), .q(q3));
  c736000038_ff #(.W(3)) f4(.ck(g2), .rn(rst_n), .en(1'b1), .d(a ^ b), .q(q4));
  assign g2 = d2[1];
  assign z = {a, b, q3, q4}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=2
module c736000039_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000039_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000039(input clk, input ck2, input rst_n, input [3:0] a, input [3:0] b, input [3:0] s, output [19:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  reg [1:0] y1;
  reg [1:0] y3;
  wire g4;
  reg t4 = 0;
  wire [3:0] q5;
  wire [3:0] q6;
  wire [3:0] q7;
  c736000039_ff #(.W(4)) f5(.ck(cv[0]), .rn(cv[1]), .en(1'b1), .d(b ^ b), .q(q5));
  assign g4 = t4;
  c736000039_ff #(.W(4)) f6(.ck(cv[0]), .rn(rst_n), .en(s[2]), .d(b ^ b), .q(q6));
  always @(posedge clk or negedge rst_n) if (!rst_n) y3 <= 0; else y3 <= {y3[0], 1'b1};
  assign cv[0] = s[3] ? clk : ck2;
  always @(posedge clk or negedge rst_n) if (!rst_n) y1 <= 0; else y1 <= {y1[0], 1'b1};
  assign cv[1] = y3[1];
  always @(posedge clk) t4 <= ~t4 ^ s[1];
  assign g1 = y1[1];
  c736000039_ff #(.W(4)) f7(.ck(ck2), .rn(g1), .en(s[1]), .d(b ^ a), .q(q7));
  assign z = {a, b, q5, q6, q7}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=2
module c736000040_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000040_icg(input ck, input en, input te, output g); reg l; always @(negedge ck) l <= en; assign g = ck & (l | te & l); endmodule
module c736000040(input clk, input ck2, input rst_n, input [3:0] a, input [3:0] b, input [3:0] s, output [31:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  reg [1:0] y3;
  wire [3:0] q4;
  struct packed {logic v; logic [3:0] d;} q5;
  reg [3:0] q6;
  wire [3:0] q7;
  reg [3:0] q8 [0:1];
  wire [3:0] v8 = q8[s[2]] + q5.d;
  wire [3:0] q9;
  always_ff @(posedge ck2 or negedge g3) if (!g3) q5 <= '0; else begin q5.v <= s[2]; if (q5.v) q5.d <= q4; end
  c736000040_icg i2(.ck(ck2), .en(s[2]), .te(1'b0), .g(g2));
  c736000040_ff #(.W(4)) f7(.ck(g1), .rn(g3), .en(1'b1), .d(b ^ q6), .q(q7));
  c736000040_ff #(.W(4)) f4(.ck(g2), .rn(g3), .en(s[2]), .d(a ^ b), .q(q4));
  c736000040_icg i1(.ck(ck2), .en(s[1]), .te(1'b0), .g(g1));
  always @(posedge g2) begin q8[s[0]] <= q4; if (s[1]) q8[1] <= q8[0]; end
  assign g3 = y3[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) y3 <= 0; else y3 <= {y3[0], 1'b1};
  always_latch if (g2) q6 = a;
  c736000040_ff #(.W(4)) f9(.ck(g1), .rn(g3), .en(s[2]), .d(a ^ q6), .q(q9));
  assign z = {a, b, q4, q5.d, q6, q7, v8, q9}; assign y = {s[0], s[1], s[2], q5.v};
endmodule

//C clk=2,ck2=6@1
module c736000042_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000042_icg(input ck, input en, input te, output g); logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1]; endmodule
module c736000042(input clk, input ck2, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [55:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [2:0] d2;
  wire g3;
  reg [1:0] d3;
  wire g4;
  reg t4 = 0;
  reg [7:0] q5 [0:1];
  wire [7:0] v5 = q5[s[2]] + a;
  wire [7:0] q6;
  wire [7:0] q7;
  reg [7:0] q8 [0:1];
  wire [7:0] v8 = q8[s[2]] + q6;
  reg [7:0] q9; reg e9;
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always @(posedge g1) begin e9 <= s[0]; q9 <= e9 ? v5 : v5; end
  c736000042_ff #(.W(8)) f6(.ck(g1), .rn(rst_n), .en(s[2]), .d(a ^ b), .q(q6));
  assign g3 = d3[1];
  c736000042_ff #(.W(8)) f7(.ck(g2), .rn(rst_n), .en(1'b1), .d(b ^ v5), .q(q7));
  assign g4 = t4;
  always @(negedge ck2) t4 <= ~t4 ^ s[2];
  assign g2 = d2[0];
  assign g1 = ~ck2;
  always @(posedge g2) begin q8[s[0]] <= v5; if (s[1]) q8[1] <= q8[0]; end
  always @(posedge g2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  always @(posedge g3) begin q5[s[0]] <= b; if (s[1]) q5[1] <= q5[0]; end
  assign z = {a, b, v5, q6, q7, v8, q9}; assign y = {s[0], s[1], s[2], e9};
endmodule

//C clk=2
module c736000043_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000043_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000043(input clk, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [4:0] z, output [3:0] y);
  wire g1;
  reg [1:0] d1;
  wire g2;
  reg [2:0] d2;
  wire g3;
  reg [1:0] d3;
  wire [0:0] q4;
  reg [0:0] q5 [0:1];
  wire [0:0] v5 = q5[s[2]] + a;
  wire [0:0] q6;
  assign g2 = d2[0];
  c736000043_ff #(.W(1)) f6(.ck(g3), .rn(rst_n), .en(s[0]), .d(b ^ b), .q(q6));
  assign g3 = d3[0];
  always @(posedge g2) begin q5[s[0]] <= b; if (s[1]) q5[1] <= q5[0]; end
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  c736000043_ff #(.W(1)) f4(.ck(g1), .rn(rst_n), .en(s[2]), .d(b ^ a), .q(q4));
  assign g1 = d1[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  always @(posedge g2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  assign z = {a, b, q4, v5, q6}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000044_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000044_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000044(input clk, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [3:0] z, output [3:0] y);
  wire g1;
  reg [2:0] d1;
  wire g2;
  wire g3;
  reg [0:0] q4; reg e4;
  struct packed {logic v; logic [0:0] d;} q5;
  assign g1 = d1[1];
  always @(posedge clk) begin e4 <= s[2]; q4 <= e4 ? a : b; end
  assign g3 = s[3] ? g2 : g1;
  assign g2 = ~clk;
  always @(posedge clk or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  always_ff @(negedge g1 or negedge rst_n) if (!rst_n) q5 <= '0; else begin q5.v <= e4; if (q5.v) q5.d <= a; end
  assign z = {a, b, q4, q5.d}; assign y = {s[1], s[2], e4, q5.v};
endmodule

//C clk=2
module c736000045_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000045_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000045(input clk, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [197:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg t2 = 0;
  wire g3;
  reg [1:0] d3;
  wire g4;
  reg [32:0] q5; reg e5;
  wire [32:0] q6;
  wire [32:0] q7;
  wire [32:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  assign g4 = ~g2;
  c736000045_icg i1(.ck(clk), .en(s[2]), .te(1'b0), .g(g1));
  always @(posedge clk) begin e5 <= s[1]; q5 <= e5 ? b : b; end
  always @(posedge g1) t2 <= ~t2 ^ s[2];
  assign g2 = t2;
  c736000045_ff #(.W(33)) f8(.ck(clk), .rn(rst_n), .en(1'b1), .d(b ^ b), .q(q8));
  c736000045_ff #(.W(33)) f6(.ck(g3), .rn(rst_n), .en(s[2]), .d(b ^ b), .q(q6));
  assign g3 = d3[0];
  c736000045_ff #(.W(33)) f7(.ck(g4), .rn(rst_n), .en(s[1]), .d(a ^ q6), .q(q7));
  assign z = {a, b, q5, q6, q7, q8}; assign y = {s[0], s[1], s[2], e5};
endmodule

//C clk=2
module c736000046_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000046_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000046(input clk, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [47:0] z, output [3:0] y);
  wire g1;
  reg t1 = 0;
  wire g2;
  wire g3;
  wire g4;
  reg [2:0] d4;
  wire g5;
  reg [2:0] d5;
  wire [7:0] q6;
  wire [7:0] q7;
  wire [7:0] q8;
  reg [7:0] q9; reg e9;
  c736000046_ff #(.W(8)) f8(.ck(g1), .rn(rst_n), .en(s[2]), .d(q6 ^ b), .q(q8));
  assign g2 = ~g1;
  c736000046_ff #(.W(8)) f7(.ck(g5), .rn(rst_n), .en(s[2]), .d(q6 ^ b), .q(q7));
  assign g5 = d5[0];
  c736000046_icg i3(.ck(g2), .en(s[1]), .te(s[3]), .g(g3));
  always @(posedge g2 or negedge rst_n) if (!rst_n) d4 <= 0; else d4 <= d4 + 1;
  c736000046_ff #(.W(8)) f6(.ck(g4), .rn(rst_n), .en(s[2]), .d(a ^ b), .q(q6));
  assign g4 = d4[0];
  always @(posedge g4) begin e9 <= s[0]; q9 <= e9 ? a : q7; end
  always @(posedge clk) t1 <= ~t1 ^ s[1];
  assign g1 = t1;
  always @(posedge g4 or negedge rst_n) if (!rst_n) d5 <= 0; else d5 <= d5 + 1;
  assign z = {a, b, q6, q7, q8, q9}; assign y = {s[0], s[1], s[2], e9};
endmodule

//C clk=2
module c736000047_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000047_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000047(input clk, input rst_n, input [3:0] a, input [3:0] b, input [3:0] s, output [27:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  reg [1:0] y2;
  wire g3;
  reg t4 = 0;
  wire [3:0] q6;
  wire [3:0] q7;
  wire [3:0] q8;
  wire [3:0] q9;
  wire [3:0] q10;
  always @(posedge clk) t4 <= ~t4 ^ s[0];
  always @(posedge g1 or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  assign cv[2] = g1 & s[1];
  c736000047_ff #(.W(4)) f10(.ck(g3), .rn(cv[0]), .en(s[1]), .d(q8 ^ q8), .q(q10));
  c736000047_ff #(.W(4)) f7(.ck(cv[2]), .rn(rst_n), .en(s[1]), .d(b ^ b), .q(q7));
  c736000047_ff #(.W(4)) f6(.ck(cv[2]), .rn(cv[0]), .en(s[2]), .d(a ^ a), .q(q6));
  c736000047_ff #(.W(4)) f9(.ck(clk), .rn(cv[0]), .en(s[1]), .d(q7 ^ q7), .q(q9));
  assign cv[0] = y2[1];
  assign cv[1] = t4;
  c736000047_icg i3(.ck(clk), .en(s[1]), .te(1'b0), .g(g3));
  c736000047_icg i1(.ck(clk), .en(s[2]), .te(s[3]), .g(g1));
  c736000047_ff #(.W(4)) f8(.ck(cv[1]), .rn(rst_n), .en(s[2]), .d(q6 ^ q7), .q(q8));
  assign z = {a, b, q6, q7, q8, q9, q10}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=2
module c736000048_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000048_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000048(input clk, input ck2, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [164:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg t2 = 0;
  wire g3;
  wire g4;
  reg [1:0] y4;
  wire g5;
  struct packed {logic v; logic [32:0] d;} q6;
  wire [32:0] q7;
  wire [32:0] q8;
  c736000048_icg i5(.ck(g3), .en(s[0]), .te(s[3]), .g(g5));
  always @(posedge clk or negedge rst_n) if (!rst_n) y4 <= 0; else y4 <= {y4[0], 1'b1};
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) q6 <= '0; else begin q6.v <= s[0]; if (q6.v) q6.d <= a; end
  c736000048_icg i3(.ck(clk), .en(s[1]), .te(s[3]), .g(g3));
  assign g1 = s[3] ? clk : ck2;
  assign g4 = y4[1];
  c736000048_ff #(.W(33)) f8(.ck(g1), .rn(rst_n), .en(s[0]), .d(a ^ q6.d), .q(q8));
  c736000048_ff #(.W(33)) f7(.ck(g3), .rn(g4), .en(s[1]), .d(q6.d ^ b), .q(q7));
  assign g2 = t2;
  always @(posedge g1) t2 <= ~t2 ^ s[2];
  assign z = {a, b, q6.d, q7, q8}; assign y = {s[0], s[1], s[2], q6.v};
endmodule

//C clk=2,ck2=6@1
module c736000049_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000049_icg(input ck, input en, input te, output g); logic [1:0] v; always_latch if (!ck) v[0] = en; assign v[1] = ck & v[0]; assign g = v[1]; endmodule
module c736000049(input clk, input ck2, input rst_n, input [2:0] a, input [2:0] b, input [3:0] s, output [17:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  reg [2:0] d3;
  wire g4;
  wire [2:0] q5;
  wire [2:0] q6;
  reg [2:0] q7; reg e7;
  reg [2:0] q8 [0:1];
  wire [2:0] v8 = q8[s[2]] + b;
  c736000049_ff #(.W(3)) f6(.ck(g1), .rn(rst_n), .en(s[0]), .d(b ^ q5), .q(q6));
  c736000049_icg i2(.ck(clk), .en(s[2]), .te(s[3]), .g(g2));
  always @(posedge g1) begin q8[s[0]] <= q7; if (s[1]) q8[1] <= q8[0]; end
  assign g1 = ck2 & s[2];
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  c736000049_ff #(.W(3)) f5(.ck(ck2), .rn(rst_n), .en(s[0]), .d(b ^ b), .q(q5));
  assign g3 = d3[1];
  assign g4 = ~g1;
  always @(posedge g1) begin e7 <= s[1]; q7 <= e7 ? a : q5; end
  assign z = {a, b, q5, q6, q7, v8}; assign y = {s[0], s[1], s[2], e7};
endmodule

//C clk=2,ck2=2
module c736000050_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(negedge ck or negedge rn) if (~rn) q <= 1; else if (en) q <= d + q; endmodule
module c736000050_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000050(input clk, input ck2, input rst_n, input [2:0] a, input [2:0] b, input [3:0] s, output [23:0] z, output [3:0] y);
  wire g1;
  reg [1:0] y1;
  wire g2;
  reg [2:0] d2;
  wire [2:0] q3;
  wire [2:0] q4;
  struct packed {logic v; logic [2:0] d;} q5;
  wire [2:0] q6;
  reg [2:0] q7;
  reg [2:0] q8;
  assign g2 = d2[0];
  always_ff @(negedge g2 or negedge rst_n) if (!rst_n) q5 <= '0; else begin q5.v <= s[2]; if (q5.v) q5.d <= q3; end
  assign g1 = y1[1];
  c736000050_ff #(.W(3)) f3(.ck(clk), .rn(g1), .en(s[1]), .d(b ^ a), .q(q3));
  always @(posedge clk or negedge rst_n) if (!rst_n) y1 <= 0; else y1 <= {y1[0], 1'b1};
  c736000050_ff #(.W(3)) f6(.ck(ck2), .rn(g1), .en(q5.v), .d(q4 ^ q3), .q(q6));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always_latch if (q5.v) q7 = q5.d;
  always_latch if (ck2) q8 = q3;
  c736000050_ff #(.W(3)) f4(.ck(clk), .rn(g1), .en(s[0]), .d(q3 ^ b), .q(q4));
  assign z = {a, b, q3, q4, q5.d, q6, q7, q8}; assign y = {s[0], s[1], s[2], q5.v};
endmodule

//C clk=2
module c736000054_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000054_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000054(input clk, input rst_n, input [3:0] a, input [3:0] b, input [3:0] s, output [27:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  reg [2:0] d2;
  reg [3:0] q3; reg e3;
  wire [3:0] q4;
  reg [3:0] q5;
  wire [3:0] q6;
  wire [3:0] q7;
  always @(posedge clk) begin e3 <= s[0]; q3 <= e3 ? b : a; end
  c736000054_icg i1(.ck(clk), .en(s[1]), .te(1'b0), .g(cv[0]));
  c736000054_ff #(.W(4)) f6(.ck(cv[0]), .rn(rst_n), .en(s[0]), .d(q5 ^ a), .q(q6));
  c736000054_ff #(.W(4)) f4(.ck(cv[0]), .rn(rst_n), .en(s[1]), .d(b ^ a), .q(q4));
  always @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= d2 + 1;
  always_latch if (clk) q5 = a;
  c736000054_ff #(.W(4)) f7(.ck(cv[1]), .rn(rst_n), .en(s[2]), .d(a ^ q5), .q(q7));
  assign cv[1] = d2[0];
  assign z = {a, b, q3, q4, q5, q6, q7}; assign y = {s[0], s[1], s[2], e3};
endmodule

//C clk=2
module c736000055_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck) if (!rn) q <= {W{1'b1}}; else if (en) q <= d; endmodule
module c736000055_icg(input ck, input en, input te, output g); reg l; always @(ck or en or te) if (~ck) l <= en | te; assign g = l && ck; endmodule
module c736000055(input clk, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [6:0] z, output [3:0] y);
  wire g1;
  wire g2;
  reg [0:0] q3;
  wire [0:0] q4;
  reg [0:0] q5 [0:1];
  wire [0:0] v5 = q5[s[2]] + q3;
  wire [0:0] q6;
  reg [0:0] q7;
  c736000055_ff #(.W(1)) f6(.ck(g1), .rn(rst_n), .en(1'b1), .d(v5 ^ q3), .q(q6));
  always_latch if (s[2]) q3 = b;
  assign g1 = clk & s[1];
  always @(posedge g1) begin q5[s[0]] <= q3; if (s[1]) q5[1] <= q5[0]; end
  c736000055_icg i2(.ck(g1), .en(s[2]), .te(s[3]), .g(g2));
  c736000055_ff #(.W(1)) f4(.ck(g2), .rn(rst_n), .en(s[0]), .d(b ^ q3), .q(q4));
  always_latch if (s[0]) q7 = a;
  assign z = {a, b, q3, q4, v5, q6, q7}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=6@1
module c736000057_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000057_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000057(input clk, input ck2, input rst_n, input [0:0] a, input [0:0] b, input [3:0] s, output [3:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  reg t3 = 0;
  wire [0:0] q4;
  reg [0:0] q5;
  assign g3 = t3;
  c736000057_ff #(.W(1)) f4(.ck(ck2), .rn(rst_n), .en(s[2]), .d(a ^ b), .q(q4));
  always_latch if (clk) q5 = b;
  assign g2 = clk & s[2];
  always @(posedge ck2) t3 <= ~t3 ^ s[2];
  c736000057_icg i1(.ck(clk), .en(s[2]), .te(1'b0), .g(g1));
  assign z = {a, b, q4, q5}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2
module c736000058_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000058_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000058(input clk, input rst_n, input [69:0] a, input [69:0] b, input [3:0] s, output [279:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  reg [1:0] y1;
  wire g2;
  reg [2:0] d3;
  reg [1:0] y4;
  wire [69:0] q5;
  struct packed {logic v; logic [69:0] d;} q6;
  assign cv[1] = d3[0];
  assign cv[0] = y1[1];
  always @(posedge clk or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  always @(posedge clk or negedge rst_n) if (!rst_n) y1 <= 0; else y1 <= {y1[0], 1'b1};
  c736000058_ff #(.W(70)) f5(.ck(g2), .rn(cv[2]), .en(s[1]), .d(b ^ b), .q(q5));
  always @(posedge cv[1] or negedge rst_n) if (!rst_n) y4 <= 0; else y4 <= {y4[0], 1'b1};
  always_ff @(posedge g2 or negedge cv[0]) if (!cv[0]) q6 <= '0; else begin q6.v <= s[2]; if (q6.v) q6.d <= a; end
  assign g2 = clk & s[1];
  assign cv[2] = y4[1];
  assign z = {a, b, q5, q6.d}; assign y = {s[0], s[1], s[2], q6.v};
endmodule

//C clk=2,ck2=6@1
module c736000059_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000059_icg(input ck, input en, input te, output g); reg l; always_latch if (!ck) l = en | te; assign g = ck & l; endmodule
module c736000059(input clk, input ck2, input rst_n, input [32:0] a, input [32:0] b, input [3:0] s, output [197:0] z, output [3:0] y);
  wire g1;
  wire g2;
  wire g3;
  wire g4;
  reg t4 = 0;
  struct packed {logic v; logic [32:0] d;} q5;
  reg [32:0] q6;
  wire [32:0] q7;
  struct packed {logic v; logic [32:0] d;} q8;
  c736000059_ff #(.W(33)) f7(.ck(ck2), .rn(rst_n), .en(s[1]), .d(a ^ q5.d), .q(q7));
  assign g2 = s[3] ? g1 : ck2;
  c736000059_icg i3(.ck(g1), .en(s[1]), .te(1'b0), .g(g3));
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) q8 <= '0; else begin q8.v <= q5.v; if (q8.v) q8.d <= q5.d; end
  always_ff @(negedge g2 or negedge rst_n) if (!rst_n) q5 <= '0; else begin q5.v <= s[2]; if (q5.v) q5.d <= b; end
  always_latch if (g2) q6 = b;
  assign g4 = t4;
  always @(posedge ck2) t4 <= ~t4 ^ s[1];
  assign g1 = clk & s[0];
  assign z = {a, b, q5.d, q6, q7, q8.d}; assign y = {s[1], s[2], q5.v, q8.v};
endmodule

//C clk=2,ck2=10@3
module c736000060_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= 0; else if (en) q <= d; endmodule
module c736000060_icg(input ck, input en, input te, output g); reg l; always @* if (ck) l = en; assign g = ~(~ck & ~l); endmodule
module c736000060(input clk, input ck2, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [55:0] z, output [3:0] y);
  wire [7:0] cv; wire [7:0] rv;
  wire g1;
  reg t1 = 0;
  wire [7:0] q6;
  wire [7:0] q7;
  wire [7:0] q8;
  wire [7:0] q9;
  wire [7:0] q10;
  c736000060_ff #(.W(8)) f8(.ck(cv[2]), .rn(rst_n), .en(s[1]), .d(q6 ^ q7), .q(q8));
  assign cv[1] = g1 & s[2];
  always @(posedge ck2) t1 <= ~t1 ^ s[1];
  c736000060_ff #(.W(8)) f9(.ck(ck2), .rn(rst_n), .en(s[1]), .d(b ^ q6), .q(q9));
  assign cv[2] = ~ck2;
  assign g1 = t1;
  c736000060_ff #(.W(8)) f10(.ck(cv[0]), .rn(rst_n), .en(1'b1), .d(b ^ q8), .q(q10));
  c736000060_icg i5(.ck(cv[2]), .en(s[2]), .te(s[3]), .g(cv[3]));
  c736000060_ff #(.W(8)) f6(.ck(ck2), .rn(rst_n), .en(s[1]), .d(b ^ a), .q(q6));
  c736000060_ff #(.W(8)) f7(.ck(cv[1]), .rn(rst_n), .en(s[2]), .d(q6 ^ q6), .q(q7));
  assign cv[0] = clk & s[1];
  assign z = {a, b, q6, q7, q8, q9, q10}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

//C clk=2,ck2=6@1
module c736000061_ff #(parameter W=4)(input ck, input rn, input en, input [W-1:0] d, output reg [W-1:0] q); always_ff @(posedge ck iff en or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module c736000061_icg(input ck, input en, input te, output g); wire l; assign l = ck ? l : en; assign g = l & ck; endmodule
module c736000061(input clk, input ck2, input rst_n, input [7:0] a, input [7:0] b, input [3:0] s, output [55:0] z, output [3:0] y);
  wire g1;
  reg [2:0] d1;
  wire g2;
  reg [1:0] y2;
  wire g3;
  reg [1:0] d3;
  wire g4;
  reg t4 = 0;
  wire [7:0] q5;
  reg [7:0] q6;
  wire [7:0] q7;
  reg [7:0] q8 [0:1];
  wire [7:0] v8 = q8[s[2]] + q6;
  reg [7:0] q9 [0:1];
  wire [7:0] v9 = q9[s[2]] + a;
  assign g3 = d3[1];
  always @(negedge g3) t4 <= ~t4 ^ s[1];
  always @(posedge ck2) begin q9[s[0]] <= q7; if (s[1]) q9[1] <= q9[0]; end
  c736000061_ff #(.W(8)) f5(.ck(clk), .rn(rst_n), .en(s[1]), .d(a ^ a), .q(q5));
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d1 <= 0; else d1 <= d1 + 1;
  assign g1 = d1[1];
  assign g4 = t4;
  always @(posedge ck2 or negedge rst_n) if (!rst_n) d3 <= 0; else d3 <= d3 + 1;
  c736000061_ff #(.W(8)) f7(.ck(ck2), .rn(g2), .en(s[2]), .d(b ^ b), .q(q7));
  always @(posedge clk) begin q8[s[0]] <= q5; if (s[1]) q8[1] <= q8[0]; end
  assign g2 = y2[1];
  always @(posedge ck2 or negedge rst_n) if (!rst_n) y2 <= 0; else y2 <= {y2[0], 1'b1};
  always_latch if (clk) q6 = q5;
  assign z = {a, b, q5, q6, q7, v8, v9}; assign y = {s[2], s[0], s[1], s[2]};
endmodule

module t(input  clk, input  rst_n_, input [1:0] a__1_0_, input [1:0] b__1_0_, input [3:0] s__3_0_, input  ck2_, input [7:0] a__7_0_, input [7:0] b__7_0_, input [32:0] a__32_0_, input [32:0] b__32_0_, input [69:0] a__69_0_, input [69:0] b__69_0_, input [0:0] a__0_0_, input [0:0] b__0_0_, input [2:0] a__2_0_, input [2:0] b__2_0_, input [3:0] a__3_0_, input [3:0] b__3_0_, output [9:0] o0_z, output [3:0] o0_y, output [9:0] o1_z, output [3:0] o1_y, output [55:0] o2_z, output [3:0] o2_y, output [197:0] o3_z, output [3:0] o3_y, output [9:0] o4_z, output [3:0] o4_y, output [279:0] o5_z, output [3:0] o5_y, output [131:0] o6_z, output [3:0] o6_y, output [279:0] o7_z, output [3:0] o7_y, output [197:0] o8_z, output [3:0] o8_y, output [63:0] o9_z, output [3:0] o9_y, output [419:0] o10_z, output [3:0] o10_y, output [11:0] o11_z, output [3:0] o11_y, output [7:0] o12_z, output [3:0] o12_y, output [349:0] o13_z, output [3:0] o13_y, output [4:0] o14_z, output [3:0] o14_y, output [7:0] o15_z, output [3:0] o15_y, output [6:0] o16_z, output [3:0] o16_y, output [5:0] o17_z, output [3:0] o17_y, output [7:0] o18_z, output [3:0] o18_y, output [7:0] o19_z, output [3:0] o19_y, output [263:0] o20_z, output [3:0] o20_y, output [419:0] o21_z, output [3:0] o21_y, output [39:0] o22_z, output [3:0] o22_y, output [419:0] o23_z, output [3:0] o23_y, output [489:0] o24_z, output [3:0] o24_y, output [15:0] o25_z, output [3:0] o25_y, output [13:0] o26_z, output [3:0] o26_y, output [11:0] o27_z, output [3:0] o27_y, output [11:0] o28_z, output [3:0] o28_y, output [11:0] o29_z, output [3:0] o29_y, output [19:0] o30_z, output [3:0] o30_y, output [31:0] o31_z, output [3:0] o31_y, output [55:0] o32_z, output [3:0] o32_y, output [4:0] o33_z, output [3:0] o33_y, output [3:0] o34_z, output [3:0] o34_y, output [197:0] o35_z, output [3:0] o35_y, output [47:0] o36_z, output [3:0] o36_y, output [27:0] o37_z, output [3:0] o37_y, output [164:0] o38_z, output [3:0] o38_y, output [17:0] o39_z, output [3:0] o39_y, output [23:0] o40_z, output [3:0] o40_y, output [27:0] o41_z, output [3:0] o41_y, output [6:0] o42_z, output [3:0] o42_y, output [3:0] o43_z, output [3:0] o43_y, output [279:0] o44_z, output [3:0] o44_y, output [197:0] o45_z, output [3:0] o45_y, output [55:0] o46_z, output [3:0] o46_y, output [55:0] o47_z, output [3:0] o47_y);
 c736000000 u0(.clk(clk), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o0_z), .y(o0_y));
 c736000001 u1(.clk(clk), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o1_z), .y(o1_y));
 c736000003 u2(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o2_z), .y(o2_y));
 c736000004 u3(.clk(clk), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o3_z), .y(o3_y));
 c736000005 u4(.clk(clk), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o4_z), .y(o4_y));
 c736000006 u5(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o5_z), .y(o5_y));
 c736000008 u6(.clk(clk), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o6_z), .y(o6_y));
 c736000010 u7(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o7_z), .y(o7_y));
 c736000011 u8(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o8_z), .y(o8_y));
 c736000012 u9(.clk(clk), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o9_z), .y(o9_y));
 c736000014 u10(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o10_z), .y(o10_y));
 c736000015 u11(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o11_z), .y(o11_y));
 c736000016 u12(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o12_z), .y(o12_y));
 c736000017 u13(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o13_z), .y(o13_y));
 c736000018 u14(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o14_z), .y(o14_y));
 c736000020 u15(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o15_z), .y(o15_y));
 c736000021 u16(.clk(clk), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o16_z), .y(o16_y));
 c736000023 u17(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o17_z), .y(o17_y));
 c736000024 u18(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o18_z), .y(o18_y));
 c736000026 u19(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o19_z), .y(o19_y));
 c736000027 u20(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o20_z), .y(o20_y));
 c736000028 u21(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o21_z), .y(o21_y));
 c736000029 u22(.clk(clk), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o22_z), .y(o22_y));
 c736000030 u23(.clk(clk), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o23_z), .y(o23_y));
 c736000031 u24(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o24_z), .y(o24_y));
 c736000032 u25(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o25_z), .y(o25_y));
 c736000033 u26(.clk(clk), .rst_n(rst_n_), .a(a__1_0_), .b(b__1_0_), .s(s__3_0_), .z(o26_z), .y(o26_y));
 c736000034 u27(.clk(clk), .rst_n(rst_n_), .a(a__2_0_), .b(b__2_0_), .s(s__3_0_), .z(o27_z), .y(o27_y));
 c736000035 u28(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__2_0_), .b(b__2_0_), .s(s__3_0_), .z(o28_z), .y(o28_y));
 c736000038 u29(.clk(clk), .rst_n(rst_n_), .a(a__2_0_), .b(b__2_0_), .s(s__3_0_), .z(o29_z), .y(o29_y));
 c736000039 u30(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__3_0_), .b(b__3_0_), .s(s__3_0_), .z(o30_z), .y(o30_y));
 c736000040 u31(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__3_0_), .b(b__3_0_), .s(s__3_0_), .z(o31_z), .y(o31_y));
 c736000042 u32(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o32_z), .y(o32_y));
 c736000043 u33(.clk(clk), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o33_z), .y(o33_y));
 c736000044 u34(.clk(clk), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o34_z), .y(o34_y));
 c736000045 u35(.clk(clk), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o35_z), .y(o35_y));
 c736000046 u36(.clk(clk), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o36_z), .y(o36_y));
 c736000047 u37(.clk(clk), .rst_n(rst_n_), .a(a__3_0_), .b(b__3_0_), .s(s__3_0_), .z(o37_z), .y(o37_y));
 c736000048 u38(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o38_z), .y(o38_y));
 c736000049 u39(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__2_0_), .b(b__2_0_), .s(s__3_0_), .z(o39_z), .y(o39_y));
 c736000050 u40(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__2_0_), .b(b__2_0_), .s(s__3_0_), .z(o40_z), .y(o40_y));
 c736000054 u41(.clk(clk), .rst_n(rst_n_), .a(a__3_0_), .b(b__3_0_), .s(s__3_0_), .z(o41_z), .y(o41_y));
 c736000055 u42(.clk(clk), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o42_z), .y(o42_y));
 c736000057 u43(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__0_0_), .b(b__0_0_), .s(s__3_0_), .z(o43_z), .y(o43_y));
 c736000058 u44(.clk(clk), .rst_n(rst_n_), .a(a__69_0_), .b(b__69_0_), .s(s__3_0_), .z(o44_z), .y(o44_y));
 c736000059 u45(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__32_0_), .b(b__32_0_), .s(s__3_0_), .z(o45_z), .y(o45_y));
 c736000060 u46(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o46_z), .y(o46_y));
 c736000061 u47(.clk(clk), .ck2(ck2_), .rst_n(rst_n_), .a(a__7_0_), .b(b__7_0_), .s(s__3_0_), .z(o47_z), .y(o47_y));
endmodule
