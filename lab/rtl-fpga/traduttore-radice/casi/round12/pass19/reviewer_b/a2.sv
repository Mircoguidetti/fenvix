module t_static1(input clk, input [3:0] a, output logic [7:0] y);
  always_ff @(posedge clk) begin static int x = 5; x = x + 1; y <= x[7:0] + 8'(a); end
endmodule
module t_static2(input clk, input [3:0] a, output logic [7:0] y);
  function static [7:0] f(input [3:0] q); reg [7:0] c; begin if (q[0]) c = q; f = c; end endfunction
  always_ff @(posedge clk) y <= f(a);
endmodule
module t_stream1(input clk, input [7:0] a, output [7:0] w, v, u, output [15:0] x);
  assign w = {<<3{a}}; assign v = {>>3{a}}; assign u = {<<{a[3:0], a[7:4]}}; assign x = {<<8{a, 8'h5a}};
endmodule
module t_stream2(input clk, input [7:0] a, output logic [3:0] w, v, output logic [7:0] x);
  always_comb {<<{w, v}} = a; always_comb {<<4{x}} = a;
endmodule
module t_stream3(input clk, input [7:0] a, output [11:0] w, output [15:0] y);
  assign w = {<<{a}}; assign y = {>>{a}};
endmodule
module t_asc1(input clk, input [0:7] a, input [2:0] i, output [0:3] w, v, output u, output logic [0:15] z);
  assign w = a[2 +: 4]; assign v = a[5 -: 4]; assign u = a[i]; always_comb begin z = 0; z[i +: 4] = a[0:3]; z[15 -: 3] = a[5:7]; end
endmodule
module t_asc2(input clk, input [31:0] a, input [1:0] i, input [1:0] j, output [7:0] w, output [3:0] v, output logic [0:3][7:0] z);
  logic [0:3][7:0] m; logic [3:0][0:7] n; assign m = a; assign n = a; assign w = m[i]; assign v = n[j][2 +: 4]; always_comb begin z = a; z[i][j +: 2] = 2'b10; z[1:2] = a[15:0]; end
endmodule
module t_neg1(input clk, input [7:0] a, input signed [2:0] i, output w, output [1:0] v);
  logic [3:-4] q; assign q = a; assign w = q[i]; assign v = q[-3 +: 2];
endmodule
module t_pat1(input clk, input [7:0] a, output [31:0] w, output [23:0] v);
  typedef struct packed { logic [7:0] x; int unsigned dummy; logic [3:0] y; } s_t; s_t s; assign s = '{dummy: 32'h7, default: a[3:0]}; assign w = {s.x, s.y, s.dummy[19:0]};
  typedef struct packed { logic [7:0] p; logic [15:0] q; } r_t; r_t r; assign r = '{q: a, p: ~a}; assign v = r;
endmodule
module t_pat2(input clk, input [7:0] a, output logic [31:0] w);
  logic [7:0] m [0:3]; always_comb begin m = '{0: a, 3: ~a, default: 8'h11}; w = {m[0], m[1], m[2], m[3]}; end
endmodule
module t_pat3(input clk, input [7:0] a, output logic [31:0] w);
  logic [7:0] m [3:0]; always_comb begin m = '{a, 8'h1, 8'h2, ~a}; w = {m[0], m[1], m[2], m[3]}; end
endmodule
module t_enum1(input clk, input rst, output logic [2:0] w);
  typedef enum logic [2:0] {A=1, B=3, C=6} e_t; e_t s; always_ff @(posedge clk) if (rst) s <= A; else s <= s.next(); assign w = s;
endmodule
module t_enum2(input clk, input [3:0] a, output logic [7:0] w, output x);
  typedef enum logic signed [3:0] {A=-1, B=3, C=-6} e_t; e_t s; always_comb s = e_t'(a); assign w = s; assign x = s < 0;
endmodule
module t_unsstruct(input clk, input [7:0] a, output [15:0] w, v, output x);
  typedef struct packed signed { logic signed [3:0] h; logic [3:0] l; } s_t; s_t s; assign s = a; assign w = s; assign v = s.h; assign x = s < 0;
endmodule
module t_casez1(input clk, input [3:0] a, output logic [2:0] w, v);
  always_comb begin casez (a) 4'b1???: w = 1; 4'b01?1: w = 2; 4'b0?1?: w = 3; default: w = 4; endcase
   casex (a) 4'b1xx0: v = 1; 4'bx1x1: v = 2; default: v = 0; endcase end
endmodule
module t_param1 #(parameter signed [3:0] P = 4'd12, parameter Q = 4'sd3 - 4'sd5, parameter [2:0] R = 9) (input clk, input signed [7:0] a, output [15:0] w, output x, output [7:0] v);
  assign w = a + P; assign x = a < P; assign v = Q + R;
endmodule
module t_for1(input clk, input [7:0] a, output logic [3:0] w, output logic [7:0] v);
  always_comb begin w = 0; for (int i = 7; i >= 0; i--) begin if (a[i]) begin w = i[3:0]; break; end end v = 0; for (int unsigned i = 0, j = 7; i < 8; i++, j--) begin if (i == 3) continue; v[i] = a[j]; end end
endmodule
