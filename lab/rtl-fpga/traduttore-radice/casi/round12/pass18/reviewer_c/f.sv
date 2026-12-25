//--- insfn
module t(input clk, input signed [7:0] a, output logic y, z, w, v); localparam signed [7:0] L = -3; typedef enum logic signed [7:0] {P=-1,Q=2} e_t;
 assign y = a inside {P, Q}; assign z = a inside {[L:8'sd4]}; assign w = a inside {-1, 5}; assign v = a inside {8'd255}; endmodule
//--- insarr
module t(input clk, input [7:0] a, output logic y, z); localparam logic [7:0] L [3] = '{1,2,255}; localparam int M [3] = '{1,2,-1}; assign y = a inside {L}; assign z = a inside {M}; endmodule
//--- strm2
module t(input clk, input [7:0] a, output logic [15:0] x, y, z, w, output [15:0] v); always_comb begin x = {<<{a}}; y = {<<{a, 4'b0}}; z = {>>{a}}; w = {8'b0, {<<{a}}}; end assign v = {<<4{a}}; endmodule
//--- strm3
module t(input clk, input [7:0] a, output logic [15:0] x, output logic [15:0] y); function automatic [15:0] f(input [15:0] i); return i; endfunction assign x = f({<<{a}}); always_ff @(posedge clk) y <= {<<{a}} + 1; endmodule
//--- strm4
module m(input [15:0] i, output [15:0] o); assign o = i; endmodule module t(input clk, input [7:0] a, input s, output [15:0] x, y); m u(.i({<<{a}}), .o(x)); assign y = s ? {<<{a}} : 16'd0; endmodule
//--- strm5
module t(input clk, input [7:0] a, output logic [3:0] x, output logic [3:0] y [2]); assign x = {<<{a}}; endmodule
//--- strm6
module t(input clk, input [31:0] a, output logic [31:0] x, output logic [7:0] y0,y1,y2,y3); logic [7:0] y [4]; always_comb begin y = {<<8{a}}; {y0,y1,y2,y3} = {y[0],y[1],y[2],y[3]}; x = {<<8{y}}; end endmodule
//--- repsg
module t(input clk, input signed [3:0] a, output [15:0] x, y, z); assign x = {2{a}}; assign y = {a}; assign z = {{4{a[3]}}, a} + a; endmodule
//--- condsz
module t(input clk, input [3:0] a, b, input c, output [7:0] x, y, z); assign x = (c ? a : b) + (a + b); assign y = {(c ? a : b) + 4'd15}; assign z = c ? a - b : 8'd1; endmodule
//--- fnret
module t(input clk, input signed [3:0] a, input [3:0] b, output [7:0] x, y, z, output signed [7:0] w); function automatic signed [3:0] f(input signed [3:0] i); return i + 1; endfunction function automatic logic [3:0] g(input signed [7:0] i); return i >>> 2; endfunction
 assign x = f(a); assign y = f(a) + b; assign z = g(a); assign w = f(b) * f(a); endmodule
//--- taskou
module t(input clk, input signed [3:0] a, output logic [7:0] x, output logic signed [7:0] y); task automatic k(input signed [3:0] i, output logic [3:0] o, output logic signed [7:0] p); o = i; p = i; endtask always_comb k(a, x, y); endmodule
//--- intov
module t(input clk, input [15:0] a, b, output [31:0] x, y, output [47:0] z, w); assign x = a * b; assign y = a * b >> 16; assign z = a * b * a; assign w = 48'(a * b) << 4; endmodule
//--- lens
module t(input clk, input [7:0] a, input [3:0] b, output [7:0] x,y,z, output u,v); assign x = {a[3:0], b} ^ '1; assign y = a & 'h0f | '1 >> 4; assign z = (a < 'd200) + (a > -'d1); assign u = a == 'hx1; assign v = (a >> 1'b1) == b; endmodule
//--- realp
module t(input clk, input [7:0] a, output [7:0] x, y, z); localparam real R = 2.5; localparam int K = R; localparam int J = int'(3.49); localparam int L = $rtoi(2.9); parameter F = 100.0/3; assign x = a + K; assign y = a + J; assign z = a * L + $clog2(33) + int'(F); endmodule
//--- strp
module t(input clk, input [7:0] a, output logic [7:0] x, output logic [31:0] y); parameter MODE = "FAST"; localparam [31:0] S = "AB"; generate if (MODE == "FAST") assign x = a + 1; else assign x = a; endgenerate assign y = S; endmodule
