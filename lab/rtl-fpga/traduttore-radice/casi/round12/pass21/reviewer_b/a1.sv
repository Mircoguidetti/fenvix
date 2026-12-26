// port sign/width
module sub_s(input signed [7:0] a, output signed [3:0] y); assign y = a[3:0]; endmodule
module t_portout(input clk, input [7:0] a, output [7:0] y, output [7:0] z); wire signed [7:0] w; sub_s u(a, w); assign y = w; wire [7:0] v; sub_s u2(a, v); assign z=v; endmodule
module sub_i(input signed [7:0] a, output [7:0] y); assign y = a; endmodule
module t_portin(input clk, input signed [3:0] a, input [3:0] b, output [7:0] y, z, w); sub_i u(a, y); sub_i u1($signed(b), z); sub_i u2(a+$signed(b), w); endmodule
module t_cast(input clk, input [3:0] a, b, input signed [3:0] s, output [7:0] y, z, w, v); assign y = 8'(a+b); assign z = 8'(s); assign w = 8'(s) + b; assign v = 6'(s) >>> 1; endmodule
module t_casesign(input clk, input signed [3:0] s, output reg [3:0] y, z); always_comb begin case (s) -1: y=1; 4'd14: y=2; -3: y=3; 5: y = 4; default: y=0; endcase case (s) 8'sd15: z=1; 8'd14: z=2; 8'hfd: z=3; default: z=0; endcase end endmodule
module t_partsel(input clk, input signed [3:0] s, output y, output [7:0] z, w); assign y = s[3:0] < 0; assign z = s[3:0]; assign w = s[3:0] + 4'sd0; endmodule
typedef logic signed [7:0] s8_t; typedef logic [7:0] u8_t;
module t_packsign(input clk, input [31:0] a, output [15:0] y, z, w, v); logic signed [3:0][7:0] p; s8_t [3:0] q; assign p = a; assign q = a; assign y = p[1]; assign z = q[1]; assign w = p[1] >>> 2; assign v = q[2] >>> 2; endmodule
module t_structsign(input clk, input [15:0] a, output [15:0] y, z, w); struct packed signed { logic signed [7:0] h; logic [7:0] l;} p; assign p = a; assign y = p.h; assign z = p >>> 3; assign w = p < 0 ? 1 : 2; endmodule
module t_enumsign(input clk, input [2:0] a, output [7:0] y, output z); typedef enum logic signed [2:0] {A=-1, B=0, C=1} e_t; e_t e; assign e = e_t'(a); assign y = e; assign z = e < B; endmodule
module t_ucase(input clk, input [2:0] a, output reg [3:0] y, z, w, v); always_comb begin unique case (1'b1) a[0]: y=1; a[1]: y=2; a[2]: y=3; default: y=0; endcase unique casez (a) 3'b1??: z=1; 3'b?1?: z=2; 3'b??1: z = 3; default: z=0; endcase unique0 case (1'b1) a[0]: w=1; a[1]: w=2; default: w=5; endcase priority case (1'b1) a[0]: v=1; a[1]: v=2; default: v=5; endcase end endmodule
module t_pcase(input clk, input [2:0] a, output reg [3:0] y); always @* begin case (1'b1) // synopsys parallel_case full_case
 a[0]: y=1; a[1]: y=2; a[2]: y=3; default: y=0; endcase end endmodule
module t_pcase2(input clk, input [2:0] a, output reg [3:0] y); always @* begin (* parallel_case, full_case *) case (1'b1) a[0]: y=1; a[1]: y=2; a[2]: y=3; default: y=0; endcase end endmodule
module t_staticinit(input clk, input [7:0] a, output reg [7:0] y, z); always_comb begin int n; n = 0; for (int i=0;i<8;i++) n = n + a[i]; y = n; end always_ff @(posedge clk) begin automatic logic [7:0] t = a; t = t + 1; z <= t; end endmodule
module t_staticfn(input clk, input [7:0] a, output reg [7:0] y); function [7:0] cnt(input [7:0] x); integer i; begin cnt = 0; for (i=0;i<8;i=i+1) if (x[i]) cnt = cnt + 1; end endfunction always @(posedge clk) y <= cnt(a); endmodule
module t_staticloc(input clk, input [7:0] a, output reg [7:0] y); function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t; end endfunction always @(posedge clk) y <= f(a); endmodule
module t_staticini(input clk, input [7:0] a, output reg [7:0] y); function [7:0] f(input [7:0] x); static reg [7:0] t = 3; begin t = t + x; f = t; end endfunction always @(posedge clk) y <= f(a); endmodule
module t_opass(input clk, input signed [7:0] s, input [3:0] b, output reg [7:0] y, z, w, v); always_comb begin y = s; y >>>= 1; z = s; z /= 3; w = b; w -= s; w *= b; v = s; v %= 5; end endmodule
module t_shift64(input clk, input [5:0] n, output [63:0] y, z, w); assign y = 1 << n; assign z = 'h1 << n; assign w = {32{1'b1}} << n; endmodule
module t_cmp(input clk, input signed [7:0] s, input [7:0] u, output [7:0] y); localparam N = 4; localparam [3:0] M = 3; assign y = {s < u, s < N, s < M, s > -1, s < 8'd3, s == -1, u == -1, u > -3}; endmodule
module t_tern(input clk, input c, input signed [3:0] s, input [3:0] u, output [7:0] y, z, w); assign y = c ? s : u; assign z = c ? s : 4'sd1; assign w = c ? s : 0; endmodule
module t_lits(input clk, input [3:0] a, output [15:0] y, z, w, v); assign y = 'b1; assign z = '1; assign w = a + '1; assign v = {4'hf, a} == '1; endmodule
module t_red(input clk, input [3:0] a, b, output [7:0] y); assign y = {~&a, ~|a, ~^a, ^~a, &a == b[0], !a + 1'b1, -a == b, ~a == 4'(~b)}; endmodule
