module t_sc1(input clk, input a, input [3:0] b, output logic [3:0] y);
  logic [3:0] cnt; function automatic logic f(input logic x); cnt = cnt + 1; return x; endfunction
  always_comb begin cnt = b; if (a && f(b[0])) cnt = cnt ^ 8; y = cnt; end
endmodule
module t_sc2(input clk, input a, input [3:0] b, output logic [3:0] y);
  logic [3:0] cnt; function automatic logic f(input logic x); cnt = cnt + 1; return x; endfunction
  always_comb begin cnt = b; y = a ? f(b[0]) : b[1]; y = cnt; end
endmodule
module t_sc3(input clk, input a, input [3:0] b, output logic [3:0] y);
  logic z; always_comb begin y = b; z = a || (y++ == 3); y = y ^ {4{z}}; end
endmodule
module t_as1(input clk, input a, input [3:0] b, output logic [3:0] y, output logic bad);
  always_comb begin y = 0; bad = 0; assert (b != 3) y = 1; else bad = 1; end
endmodule
module t_as2(input clk, input a, input [3:0] b, output logic [3:0] y, output logic bad);
  always_comb begin y = 0; bad = 0; if (a) assert (b != 3) begin y = 1; end else bad = 1; end
endmodule
module t_sz1(input clk, input signed [7:0] s, input [7:0] u, output [15:0] y, z, w, output [15:0] v);
  assign y = 4'(s); assign z = 4'(s) + u; assign w = 12'(s) >>> 2; assign v = 16'(4'(s) + 4'sd1);
endmodule
module t_cs1(input clk, input signed [3:0] s, input [3:0] u, output logic [3:0] y, z, w);
  always_comb case (s) -1: y = 1; 4'd3: y = 2; 8'hf8: y = 3; default: y = 0; endcase
  always_comb case (s) -1: z = 1; 8'hff: z = 2; -8: z = 3; default: z = 0; endcase
  always_comb case (s) 8'sd3, -8'sd2: w = 1; 5'b11111: w = 2; default: w = 0; endcase
endmodule
module t_sg1(input clk, input signed [7:0] s, t, input [7:0] u, output [15:0] a, b, c, d, e, f, g, h);
  assign a = (s >>> 1) + u; assign b = (s / 3) + u; assign c = (s % 5) ^ u; assign d = (s < t) + u; assign e = (s + t) >>> 1; assign f = u[0] ? s : u;
  assign g = -s * u; assign h = s >>> u[2:0];
endmodule
module t_sg2(input clk, input signed [7:0] s, t, input signed [3:0] n, output [15:0] a, b, c, d, e, f, g, h);
  assign a = s << n; assign b = s >> n; assign c = s >>> n; assign d = 16'sd100 >>> n; assign e = {s, t} >>> n; assign f = $signed({s, t}) >>> n; assign g = $unsigned(s) + t; assign h = s[7:0] + t;
endmodule
module t_pe(input clk, input [1:0] v, output logic [3:0] y);
  always_ff @(posedge v) y <= y + 1;
endmodule
module t_pe2(input clk, input [1:0] v, output logic [3:0] y);
  always_ff @(negedge v) y <= y + 1;
endmodule
module t_pe3(input clk, input [1:0] v, output logic [3:0] y);
  wire [1:0] w = v + 1; always_ff @(posedge w) y <= y + 1;
endmodule
module t_pe4(input clk, input [1:0] v, output logic [3:0] y);
  always_ff @(posedge (v + 2'd1)) y <= y + 1;
endmodule
module t_pe5(input clk, input [1:0] v, output logic [3:0] y);
  always_ff @(posedge clk iff v) y <= y + 1;
endmodule
