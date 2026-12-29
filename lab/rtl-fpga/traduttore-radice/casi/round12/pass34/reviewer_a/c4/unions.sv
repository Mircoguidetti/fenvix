module t(input clk, input [31:0] w, input [1:0] s, output logic [15:0] h, output logic [7:0] b, output logic [31:0] z);
 typedef union packed { logic [31:0] w; logic [1:0][15:0] h; logic [3:0][7:0] b; struct packed { logic [3:0] a; logic signed [11:0] c; logic [15:0] d; } f; } u_t; u_t u, v;
 always_ff @(posedge clk) begin u.w <= w; v <= u; v.b[s] <= u.f.a; if (s[1]) v.f.c <= u.f.c >>> 2; end assign h = u.h[s[0]], b = v.b[s], z = v; endmodule
