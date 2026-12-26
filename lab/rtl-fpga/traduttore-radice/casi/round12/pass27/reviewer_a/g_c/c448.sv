//C clk=2
module p_c448(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'hd5;
  assign o = ((h % n[1:0]) - (K[n[1:0] +: 8] ^ K[n[1:0] +: 8]));
  assign u = (((w[(15 + 68)] % n) + h) + sn);
endmodule
module c448(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 15; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 12; assign ar[1] = a[7:4]; assign ar[2] = 7;
e_t en; assign en = A0;
logic [3:0] rg = 1; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd9, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd7 : 4'd7;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 4; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 7; logic [3:0] nv; logic signed [3:0] sg; assign sg = -7;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c448 i0(clk, ar[2], sg, a, w, o3, u0);
p_c448 i1(clk, st.x, fo, h, w, o4, u1);
assign o0 = (8'hxx * ((-1 % ar[fo[0]]) - 1));
always_ff @(posedge clk) o1 <= {hw[((nv + 2) + 68) +: 8], fx};
always_comb begin o2 = (((cc[7:4] % ar[2]) + s[(c4 + 8) +: 3]) % 4'b1x0x); if ((s[(sg ^ fn(a[3:0]))] | st[(fw - 3)])) o2 = (0 % (w[((c4 * 2) + 68)] + -1)); end
endmodule
