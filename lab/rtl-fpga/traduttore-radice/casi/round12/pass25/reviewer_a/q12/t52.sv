
module t52(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [3:0] h, t; logic [7:0] f [16], z; wire em = h == t; wire fu = 4'(h + 1) == t; always_ff @(posedge clk) if (rst) {h, t} <= 0; else begin if (c && !fu) begin f[h] <= s; h++; end if (n[0] && !em) begin z = f[t]; t++; end end assign y = h; assign e = h;
endmodule
