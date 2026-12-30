package p; typedef struct packed {logic v; logic last; logic signed [7:0] a;} in_t; typedef struct packed {logic v; logic signed [23:0] s;} ps_t; endpackage
module pe import p::*; (input clk, rst_n, ld, input logic signed [7:0] w_i, output logic signed [7:0] w_o, input in_t x_i, output in_t x_o, input ps_t s_i, output ps_t s_o); logic signed [7:0] w; assign w_o = w;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; x_o <= '0; s_o <= '0; end else begin if (ld) w <= w_i; x_o <= x_i; s_o.v <= x_i.v; if (x_i.v) s_o.s <= s_i.s + 24'(x_i.a * w); end endmodule
module t import p::*; (input clk, rst_n, ld, input logic signed [2:0][7:0] w, input in_t [2:0] x, output ps_t [2:0] s);
in_t [2:0][3:0] h; ps_t [3:0][2:0] v; logic signed [3:0][2:0][7:0] ww;
for (genvar r = 0; r < 3; r++) begin : gr assign h[r][0] = x[r]; for (genvar c = 0; c < 3; c++) begin : gc pe u(.clk, .rst_n, .ld, .w_i(ww[r][c]), .w_o(ww[r+1][c]), .x_i(h[r][c]), .x_o(h[r][c+1]), .s_i(v[r][c]), .s_o(v[r+1][c])); end end
assign v[0] = '0; assign ww[0] = w; assign s = v[3];
endmodule
