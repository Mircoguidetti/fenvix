module p3(input clk, input [7:0] a, output logic [7:0] q, r, s, t); typedef struct packed {logic [3:0] h, l;} st; st v; assign v = a;
 always @(v.h) q = v; always @({a[7:4]}) r = a; always @(a[7:4] + 4'd1) s = a; always @(a & 8'hf0) t = a; endmodule
