typedef struct packed {logic [2:0] k; logic v;} e_t;
module b1(input clk, input e_t a [0:1], input logic [3:0] m [1:0][0:2], input [0:69] w, output e_t z [2], output logic [3:0] y [0:2][1:0], output logic [0:69] ww, output var int cnt);
always_ff @(posedge clk) begin z[0] <= a[1]; z[1].k <= a[0].k; z[1].v <= ^w; foreach (y[i,j]) y[i][j] <= m[j][i] + z[j].k; ww <= {w[3:69], w[0:2]}; cnt++; end
endmodule
module b2(input \clk.x , input [3:0] \a[0] , input logic signed [3:0] int_, output logic [3:0] \o+1 , output logic \class$ );
always_ff @(posedge \clk.x ) begin \o+1 <= \a[0] + int_; \class$ <= int_ > 0; end
endmodule
module b3(input clk, input [3:0] a, output [3:0] o, output [3:0] p, output clko, output reg q = 1);
assign o = a; assign p = o; assign clko = clk; always @(posedge clk) q <= ~q & a[0]; 
endmodule
module b4 #(parameter int N = 3, parameter logic [7:0] T [0:3] = '{1, 2, 3, 4}) (input clk, input [1:0] i, input [N-1:0][7:0] a, output logic [N-1:0][7:0] o);
always_ff @(posedge clk) for (int k = 0; k < N; k++) o[k] <= a[(k + i) % N] ^ T[k[1:0] + i];
endmodule
module b5(input clk, input rst, input [7:0] a, output [7:0] o);
wire [7:0] s [0:3]; assign s[0] = a; genvar g; generate for (g = 1; g < 4; g = g + 1) begin : st reg [7:0] r; reg [7:0] mm [0:1]; always @(posedge clk) if (rst) r <= g; else begin r <= s[g-1] + mm[g & 1]; mm[a[0]] <= r; end assign s[g] = r; end endgenerate
assign o = s[3] ^ st[1].mm[1] ^ st[2].r;
endmodule
module b6(input clk, input [3:0] a, output logic [3:0] o, output logic [11:0] p);
logic [2:0][3:0] sh; always_ff @(posedge clk) begin sh <= {sh[1:0], a}; {p[3:0], p[11:4]} <= {<<4{sh}}; o <= {>>{sh[0][0], sh[1][1], sh[2][2], a[3]}}; end
endmodule
module b7(input clk, input rst_n, input [7:0] a, output logic [7:0] o);
logic [7:0] rom [0:15]; initial begin for (int i = 0; i < 16; i++) begin rom[i] = 0; for (int j = 0; j < 8; j++) if ((i * 37 + j) % 3 == 0) rom[i][j] = 1; end rom[3] ^= 8'h0f; end
logic [3:0] ad; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ad <= 0; else ad <= ad + a[3:0]; always_ff @(posedge clk) o <= rom[ad] + rom[a[7:4]];
endmodule
module b8(input clk, input rst_n, input [7:0] a, output logic [7:0] o, output logic [3:0] n);
int x; always_ff @(posedge clk or negedge rst_n) if (!rst_n) x <= -5; else x <= x + $signed(a) / 3; assign o = x % 7; assign n = x >>> 2;
endmodule
module b9(input clk, input rst_n, input [7:0] a, output logic [7:0] o, output logic [3:0] n);
bit [127:0] acc; always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= 128'h1; else acc <= {acc[119:0], a} ^ (acc >> a[6:0]) ^ (acc[a[6:0] -: 9] * 128'd3); assign o = acc[127:120]; assign n = acc[a[6:0] +: 4];
endmodule
