module t_dc1(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg en; always @(posedge clk) en <= #1 d; wire g = clk & en; always @(posedge g) y <= a;
endmodule
module t_dc2(input clk, input rst, input [7:0] a, output reg [7:0] y, output reg [3:0] z);
  reg dv; always @(posedge clk) if (rst) dv <= #1 0; else dv <= #1 ~dv; always @(posedge dv) y <= #1 a; always @(posedge clk) z <= #1 y;
endmodule
module t_dc3(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg en; always @(posedge clk) en <= #1 d; always @* if (clk & en) y = a;
endmodule
module t_dc4(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg [1:0] r; always @(posedge clk) r <= #1 {r[0], d}; always @(posedge clk or negedge r[1]) if (!r[1]) y <= #1 0; else y <= #1 y + a;
endmodule
module t_v1(input clk, input signed [3:0] a, b, output [7:0] y, z, output signed [7:0] w);
  wire signed [3:0] m = a + b; assign y = {m}; assign z = m[3:0]; assign w = m[3:0];
endmodule
module t_v2(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  always_comb begin y = a >>> 1; z = b + (a >>> 1); w = (a >>> 1) ^ 8'd0; k = a[0] ? a : b; end
endmodule
module t_v3(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  always_comb begin y = signed'(b); z = 6'(a); w = unsigned'(a); k = byte'(a) + 1; end
endmodule
module t_v4(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  typedef logic signed [5:0] T; typedef logic [5:0] U;
  always_comb begin y = T'(b); z = T'(a); w = U'(a); k = T'(a + b); end
endmodule
module t_v5(input clk, input signed [3:0] a, input [3:0] b, output reg [15:0] y, z, w, k);
  typedef struct packed signed {logic [3:0] p; logic [3:0] q;} S; S s; typedef struct packed {logic signed [3:0] p; logic [3:0] q;} R; R r;
  always_comb begin s = {a, b}; r = {a, b}; y = s; z = r.p; w = r; k = s.p + s; end
endmodule
module t_v6(input clk, input signed [3:0] a, input [3:0] b, output reg [15:0] y, z, w);
  function signed [7:0] f(input signed [7:0] v); return v; endfunction
  always_comb begin y = f(a); z = f(b) + 16'd0; w = f(a + b); end
endmodule
module t_v7(input clk, input [2:0] i, input [15:0] a, output reg [3:0] y, z, w, k);
  wire [0:15] n = a; wire [19:4] h = a;
  always_comb begin y = n[i +: 4]; z = n[i+4 -: 4]; w = h[i+4 +: 4]; k = n[4:7]; end
endmodule
module t_v8(input clk, input [2:0] i, input [3:0] a, output reg [0:15] y, output reg [19:4] h);
  always @(posedge clk) begin y[i +: 4] <= a; y[i+8 -: 4] <= ~a; h[i+8 -: 4] <= a; y[14:15] <= a; end
endmodule
module t_v9(input clk, input [63:0] s, input [31:0] a, input signed [31:0] b, output [31:0] y, z, w);
  assign y = a << s[40:0]; assign z = b >>> s; assign w = a >> {s[1], 32'd3};
endmodule
module t_va(input clk, input [3:0] a, b, output y, z, w, k);
  assign y = a + b > 15; assign z = a + b > 4'd15; assign w = (a + b) >> 1 > 7; assign k = {a + b} > 15;
endmodule
module t_vb(input clk, input signed [3:0] a, b, input [3:0] c, output reg [3:0] y, z, w, k);
  always_comb begin y = a / b; z = a % b; w = a / c; k = -a / 2; end
endmodule
module t_vc(input clk, input [3:0] a, input [7:0] b, output reg [7:0] y, z);
  always_comb begin casez (b) 8'b1???_????: y = 1; 8'b01??_???1: y = 2; 8'b0?1?_0?0?: y = 3; default: y = 4; endcase
   casez ({a, 4'bz}) 8'h1z: z = 1; 8'h2?: z = 2; default: z = 0; endcase end
endmodule
module t_vd(input clk, input [3:0] a, output reg [7:0] y, z, w);
  always_comb begin y = 'hfff; z = 'sd300; w = 'b1 << a; end
endmodule
module t_ve(input clk, input signed [7:0] a, output reg [15:0] y, z, w, k);
  always_comb begin y = -8'sd128; z = -(a); w = {a, -a}; k = a * a; end
endmodule
module t_vf(input clk, input [7:0] a, output reg [7:0] y, z);
  integer i; always @(posedge clk) begin y = 0; for (i = 7; i >= 0; i = i - 1) if (a[i]) y = i; z <= i; end
endmodule
module t_vg(input clk, input [7:0] a, output reg [7:0] y, z);
  reg [2:0] i; always @(posedge clk) begin y = 0; for (i = 0; i < 7; i = i + 1) if (a[i]) y = i; z <= i; end
endmodule
module t_vh(input clk, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk) begin : o integer i; y = 0; for (i = 0; i < 8; i = i + 1) begin : c if (a[i]) disable c; if (i == 6) disable o; y = y + 1; end z <= y; end
endmodule
