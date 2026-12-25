module t_sfn(input clk, input [7:0] a, b, output reg [7:0] y, z);
  function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t; end endfunction
  always @(posedge clk) begin y <= f(a); z <= f(b); end
endmodule
module t_scnt(input clk, input e, output reg [7:0] y, z);
  function automatic [7:0] nx(input [7:0] x); static reg [7:0] n = 0; n = n + 1; return n + x; endfunction
  always @(posedge clk) begin y <= nx(0); if (e) z <= nx(8'd1); end
endmodule
module t_tsk(input clk, input e, input [7:0] a, output reg [7:0] y, z);
  task acc(input [7:0] x, output [7:0] o); reg [7:0] s; begin s = s ^ x; o = s; end endtask
  initial acc.s = 0;
  always @(posedge clk) begin acc(a, y); if (e) acc(8'd1, z); end
endmodule
module t_loc(input clk, input [7:0] a, output reg [7:0] y);
  always @(posedge clk) begin : b reg [7:0] c; c = c + a; y <= c; end
endmodule
module t_loci(input clk, input [7:0] a, output reg [7:0] y);
  always @(posedge clk) begin : b static int c = 5; c = c + a; y <= c; end
endmodule
module t_inc(input clk, input [7:0] a, b, output reg [7:0] y);
  always @(a) y = a & b;
endmodule
module t_inc2(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(a or s) if (s) y = a; else y = b;
endmodule
module t_osgn(input clk, input signed [3:0] a, output [7:0] y, output signed [7:0] z);
  sub8 u(.a(a), .o(y)); sub8 v(.a(~a), .o(z));
endmodule
module sub8(input signed [3:0] a, output signed [3:0] o); assign o = a + 4'sd1; endmodule
module t_isgn(input clk, input signed [3:0] a, input [3:0] b, output [7:0] y, z, w);
  isub u(.a(a), .o(y)); isub v(.a(b), .o(z)); isub x(.a(a+b), .o(w));
endmodule
module isub(input signed [7:0] a, output signed [7:0] o); assign o = a + 8'sd1; endmodule
module t_pat(input clk, input [7:0] a, b, output [31:0] y, output [23:0] z);
  typedef struct packed {logic [7:0] p; logic [3:0] q; logic [3:0] r; logic [15:0] s;} T;
  T t; assign t = '{p: a, s: b, default: '1}; assign y = t;
  logic [2:0][7:0] m; assign m = '{2: a, default: b}; assign z = m;
endmodule
module t_str(input clk, input [15:0] a, output reg [31:0] y, z, w, k, q);
  function [15:0] r(input [15:0] x); return {<<{x}}; endfunction
  assign y = r(a);
  assign z = {16'({<<{a}})};
  assign w = a[0] ? 16'({<<{a}}) : 16'd0;
  assign k = $unsigned({<<{a}});
  always_comb begin q = 0; q = q | 16'({<<4{a}}); end
endmodule
module t_pow(input clk, input signed [7:0] x, input [31:0] u, output [31:0] p, q, r, s, t);
  assign p = u - -(x**2);
  assign q = u + (x**2 + 1);
  assign r = u + (x**2 <<< 1);
  assign s = u[0] ? x**2 : u;
  assign t = u + ~(x**2);
endmodule
module t_ci(input clk, input [3:0] a, b, input signed [3:0] s, output logic [3:0] y, z, w);
  always_comb case (a + b) inside 5'd16: y = 1; 4'd0: y = 2; [5'd17:5'd20]: y = 3; default: y = 0; endcase
  always_comb case (s) inside -1: z = 1; [4'sd2:4'sd5]: z = 2; default: z = 0; endcase
  always_comb case (a) inside [-3:-1]: w = 1; [2:5]: w = 2; default: w = 0; endcase
endmodule
module t_rep(input clk, input [1:0] a, b, output reg [7:0] y, z);
  always @(posedge clk) begin y = 0; repeat (a + b) y = y + 1; z = 0; for (int i = 0; i < a + b; i++) z = z + 1; end
endmodule
module t_rep2(input clk, input signed [2:0] a, input [2:0] b, output reg [7:0] y, z);
  always @(posedge clk) begin y = 0; repeat (a) y = y + 1; z = 0; repeat (b + 1'b1) z = z + 1; end
endmodule
module t_rep3(input clk, input [1:0] a, b, output reg [7:0] y, z);
  localparam [1:0] P = 3, Q = 2;
  always @(posedge clk) begin y = 0; repeat (P + Q) y = y + a; z = 0; repeat (P + 1'b1) z = z + 1; end
endmodule
