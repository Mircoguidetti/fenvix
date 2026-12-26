//C clk=2
module p_c327(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'h3;
  assign o = (K[(K[3:0] * 2)] | {v[15], K[3:0]});
  assign u = (n[0] ? K[n +: 8] : n);
endmodule
module c327(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 0; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 1; assign ar[1] = a[7:4]; assign ar[2] = 0;
e_t en; assign en = A1;
logic [3:0] rg = 12; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd1, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd9 : 4'd9;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 0; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 9; logic [3:0] nv; logic signed [3:0] sg; assign sg = -3;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c327 i0(clk, sg, a[3:0], a, w, o3, u0);
p_c327 i1(clk, ar[2], sg, h, w, o4, u1);
assign o0 = (st[fn(a[3:0]) +: 3] & 0);
always_ff @(posedge clk) o1 <= (h[fd] / h[fd]);
always_comb begin o2 = ((h / fx) + ((a % ar[2]) | (1 - (8'hxx % en)))); if ((hw[((sg * 2) + 64) +: 8] / hw[((sg * 2) + 64) +: 8])) o2 = (fw + a[cc[7:4] +: 3]); end
endmodule
