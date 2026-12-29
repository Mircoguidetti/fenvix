// width / sign traps in customer code
module w1(input logic clk, input logic [7:0] a, b, input logic signed [7:0] s, t, input logic [3:0] sh, input logic [2:0] k, output logic [15:0] o1, o2, o3, o4, o5, o6, o7, o8, output logic [31:0] p1, p2, p3, p4, output logic f1, f2, f3, f4, f5, f6);
 assign o1 = a + b; assign o2 = (a + b) >> 1; assign o3 = {a + b}; assign o4 = s * t; assign o5 = s * b; assign o6 = $signed(a) >>> sh; assign o7 = (s + t) >>> 1; assign o8 = {8'b0, a} << sh | -k;
 assign p1 = a - b; assign p2 = ~k; assign p3 = s < 0 ? -s : s; assign p4 = k ? s : b;
 assign f1 = s < k; assign f2 = s > -3; assign f3 = a - b < 0; assign f4 = (a - b) > 5; assign f5 = !a & b; assign f6 = -8'sd1 == 8'hff;
endmodule
module w2(input logic clk, input logic signed [15:0] x, y, input logic [4:0] n, output logic signed [15:0] q, r, u, output logic signed [31:0] z, output logic [15:0] v, w);
 localparam signed [15:0] C = -16'sd3; localparam K = 5; always_ff @(posedge clk) begin q <= x / 4; r <= x % 8; u <= (x + y + 1) / 2; z <= x * C + K; v <= x / $signed({1'b0,n}); w <= (x * y + (1 << 14)) >>> 15; end endmodule
module w3(input logic clk, input logic [511:0] a, b, input logic [8:0] s, input logic [3:0] l, output logic [511:0] q, m, output logic [9:0] pc, output logic [8:0] fz, output logic lt, eq, output logic [31:0] w, output logic [1023:0] pr);
 always_ff @(posedge clk) begin q <= a << s; m <= $signed(a) >>> s; w <= a[l*32 +: 32]; lt <= $signed(a) < $signed(b); eq <= a == b; pr <= {512'b0,a} * b[63:0]; end
 always_comb begin pc = 0; for (int i=0;i<512;i++) pc += a[i]; fz = '1; for (int i=511;i>=0;i--) if (!a[i]) fz = i; end endmodule
module w4(input logic clk, input logic [3:0][15:0] a, input logic [1:0] m, output logic [15:0] mx, output logic [1:0] am, output logic [17:0] s, output logic [15:0] av); 
 function automatic logic [17:0] fold(input logic [3:0][15:0] v); fold = 0; foreach (v[i]) fold = fold + v[i]; endfunction
 always_comb begin mx = a[0]; am = 0; for (int i=1;i<4;i++) if (a[i] > mx) begin mx = a[i]; am = i; end s = fold(a); av = (fold(a) + 2) >> 2; end endmodule
module w5(input logic clk, input logic [6:0] x, output logic [6:0] seg, output logic [9:0] bcd, output logic [15:0] ex); 
 always_comb begin bcd = 0; for (int i=6;i>=0;i--) begin if (bcd[3:0]>=5) bcd[3:0]+=3; if (bcd[7:4]>=5) bcd[7:4]+=3; bcd = {bcd[8:0], x[i]}; end end
 always_comb unique case (x[3:0]) inside 4'd0: seg=7'h3f; [4'd1:4'd3]: seg=7'h06+x; 4'b01??: seg=7'h66; default: seg='1; endcase
 always_comb case (1'b1) x[6]: ex = 16'h1 << x[3:0]; x[5]: ex = 16'hffff >> x[3:0]; x[4]: ex = {16{x[0]}}; default: ex = '{0:1'b1, 5:1'b1, default:x[1]}; endcase endmodule
