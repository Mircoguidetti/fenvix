package mp; typedef logic signed [7:0] data_t; typedef logic signed [23:0] psum_t; endpackage
interface col_if #(W=24); logic signed [W-1:0] s; logic en; endinterface
module mac import mp::*; (input clk, rst, input data_t a, output data_t ao, input logic wl, input psum_t pi, output psum_t po); data_t w, w2; psum_t acc; (* use_dsp = "yes" *) logic signed [15:0] m; assign m = a * w;
 always_ff @(posedge clk) if (rst) begin ao <= '0; po <= '0; w <= '0; w2 <= '0; end else begin ao <= a; if (wl) begin w2 <= pi[7:0]; po <= psum_t'(w2); end else begin w <= w2; po <= pi + psum_t'(m); end end endmodule
module row import mp::*; #(C=32) (input clk, rst, wl, input data_t a, input psum_t [C-1:0] pi, output psum_t [C-1:0] po); data_t h [0:C]; assign h[0] = a; for (genvar c=0;c<C;c++) begin : cc mac u(.*, .a(h[c]), .ao(h[c+1]), .pi(pi[c]), .po(po[c])); end endmodule
module mac_top import mp::*; #(R=32, C=32) (input clk, rst, wl, input data_t [R-1:0] a, input psum_t [C-1:0] pi, output logic signed [7:0] o [C], input [4:0] sh); psum_t [R:0][C-1:0] v; assign v[0] = pi; data_t [R-1:0] sk [R]; 
 always_ff @(posedge clk) begin sk[0] <= a; for (int i=1;i<R;i++) sk[i] <= sk[i-1]; end
 for (genvar r=0;r<R;r++) begin : rr row #(C) u(.clk, .rst, .wl, .a(sk[r][r]), .pi(v[r]), .po(v[r+1])); end
 for (genvar c=0;c<C;c++) always_ff @(posedge clk) begin automatic psum_t x = (v[R][c] + (24'sd1 <<< sh >>> 1)) >>> sh; o[c] <= x > 127 ? 127 : x < -128 ? -128 : x; end
endmodule
