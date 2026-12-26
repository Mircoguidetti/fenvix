//C clk=2
module p_c12(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'h14;
  assign o = (w[(n + 68) -: 4] + sn);
  assign u = (h[8 -: 4] + (1 & (K[(n ^ n) +: 8] / 4'd9)));
endmodule
module c12(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 15; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 12; assign ar[1] = a[7:4]; assign ar[2] = 9;
e_t en; assign en = A0;
logic [3:0] rg = 0; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd15, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd12 : 4'd12;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 4; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 9; logic [3:0] nv; logic signed [3:0] sg; assign sg = -1;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c12 i0(clk, fd, fo, a, w, o3, u0);
p_c12 i1(clk, fn(a[3:0]), sg, h, w, o4, u1);
assign o0 = (a + w[(sg + 68) +: 8]);
always_ff @(posedge clk) o1 <= 4'((0 ^ h[(nv ^ ar[0]) -: 4]));
always_comb begin o2 = ((3 % ar[0]) * (4'd9 ? (st[(sg + 2)] < st[(sg + 2)]) : st.x)); if ((4'b1x0x + ar[0])) o2 = ((nv ** -1) | cc[7:4]); end
endmodule
