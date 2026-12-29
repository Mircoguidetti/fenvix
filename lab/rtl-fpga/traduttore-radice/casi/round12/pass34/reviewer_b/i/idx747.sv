module t(input logic clk, g, input logic [3:0] a, b, input logic signed [3:0] s, input logic [2:0] u, input logic signed [2:0] k, input logic signed [4:0] c, input logic [6:0] q, input logic [7:0] d, output logic [63:0] y);
 typedef struct packed {logic signed [2:0] x; logic [1:0] z; logic [1:0] w;} p_t; p_t p; assign p = q;
 logic [15:0] v = 0; always @(posedge clk) v[((p.x >> 1) << 1) +: 2] <= d; assign y = v;
endmodule

