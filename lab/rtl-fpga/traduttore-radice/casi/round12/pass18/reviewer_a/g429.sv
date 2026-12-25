module sb_g18_1050000429 #(parameter P = 1)(input [1:0] x, output [3:0] y); assign y = x - P; endmodule
module g18_1050000429(input clk, input [1:0] a, input [3:0] b, input [3:0] c, input [30:0] d, input [0:0] rst, output [40:0] o0, output [40:0] o1, output [40:0] o2, output [40:0] o3, output [7:0] z1, output [3:0] z2, output [1:0] z3, output [8:0] z4, output [7:0] z5, output [4:0] z6);
 reg [11:0] q5;
 reg [0:0] q6;
 reg [0:0] q7;
 reg signed [3:0] m [0:7];
 wire signed [3:0] mq = m[c[1:0]];
 reg [4:0] w9;
 reg [8:0] w10;
 reg [7:0] w11;
 reg [7:0] t12;
 reg signed [3:0] t13;
 function [1:0] fs(input [32:0] x, input signed [0:0] y); reg signed [0:0] t; begin t = x; if (y > 2) t = t + y; fs = t; end endfunction
 function signed [6:0] fk(input signed [1:0] x); integer i; begin fk = 0; for (i = 0; i < 7; i = i + 1) if (x[i % 3]) fk = fk + (x >> i); end endfunction
 task tk(input [8:0] x, output [4:0] y, inout [2:0] z); begin y = x - z; if (x > z) z = z + 8'd95; end endtask
 always_comb begin
  w9 = (~(q7) - (q6 ^ d));
  begin : bl789593 integer i; reg [1:0] l; l = (fs(q6, {a, q6}) - d); for (i = 0; i < 2; i = i + 1) l = l ^ (w9 >> i); w9 = l; end
  if (b) w9 = (1'h1 + b); else w9 = w9 ^ (fs(d, c) + 8'd172);
 end
 always_comb begin
  w10 = b;
  begin : bl585554 integer i; reg [32:0] l; l = (-3 - q7); for (i = 0; i < 4; i = i + 1) l = l + (w10 >> i); w10 = l; end
  if ((b - a)) w10[8:1] = $signed(w9); else w10 = w10 ^ fk((0 - a));
  w10 = w10 | (fs((w9 ^ b), (-4 ~^ c)) | (-8 >>> 3));
  w10 = w10 | (fs((2'd3 >>> c[1:0]), w9) | ((3) ? d : 1'sd0));
 end
 always_comb begin
  w11 = (c | (a & d));
  if (mq) w11[0] = (w10 - q6); else w11 = w11 ^ (fs((q5 - d), (4'd10 & b)) - (-4 + q5));
 end
 always @(posedge clk or posedge rst) if (rst) q5 <= 1'd1; else begin
   if (b) q5 <= c[3:2];
   casez (q5) 4'b1??0: q5[11:8] <= (q6 >> 1); 3'b?1?: q5 <= q5 + $unsigned(d); default: q5[11:8] <= c; endcase
  end
 always @(posedge clk or posedge rst) if (rst) q6 <= 2'sd2; else begin
   casez (q7) 4'b1??0: q6 <= $unsigned(w10); 3'b?1?: q6 <= q6 + fk((q7 != q6)); default: q6 <= {q7, c}; endcase
   q6 <= ((q5 | -8) * q5[1]);
  end
 always @(posedge clk) if (rst) q7 <= 4'h7; else begin
   if ((w9 - 1'h0)) q7 <= (fs(4'sd0, ^(w11)) & (w10 * 4'hb));
  end
 always @(posedge clk) begin t13 = fk((q5 ^ w11)); tk(!(q7), t12, t13); m[c[1:0]] <= (q6 != q6); if (b) m[0] <= t12; end
 wire signed [1:0] sw; sb_g18_1050000429 #(.P('h9)) u(.x(t13), .y(sw));
 assign o0 = q5 ^ q6 ^ q7;
 assign o1 = q5;
 assign o2 = ({c, q7} <<< c[1:0]);
 assign o3 = sw + t12 + t13;
 assign z1=t12; assign z2=t13; assign z3=sw; assign z4=w10; assign z5=w11; assign z6=w9; endmodule
