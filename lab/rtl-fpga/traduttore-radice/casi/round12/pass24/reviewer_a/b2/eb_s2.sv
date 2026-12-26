package p; function automatic logic [15:0] f2(input logic [7:0] a, input logic [2:0] k); f2 = a << k; if (a[7]) f2 = ~f2; endfunction function automatic logic [15:0] e(input logic [15:0] x, input logic signed [7:0] b, input logic [2:0] n); logic [15:0] r; logic [15:0] t [2]; t[0] = x; t[1] = ~x; for (int i = 0; i < 2; i++) t[i][i*4 +: 4] = 4'(i + 3); r = t[0] ^ t[1]; return r; endfunction endpackage
module eb_s2(input clk, input [15:0] ix, input signed [7:0] ib, input [2:0] in_, output logic [15:0] o1, o2, output logic e1, e2);
function automatic logic [15:0] f2(input logic [7:0] a, input logic [2:0] k); f2 = a << k; if (a[7]) f2 = ~f2; endfunction function automatic logic [15:0] l(input logic [15:0] x, input logic signed [7:0] b, input logic [2:0] n); logic [15:0] r; logic [15:0] t [2]; t[0] = x; t[1] = ~x; for (int i = 0; i < 2; i++) t[i][i*4 +: 4] = 4'(i + 3); r = t[0] ^ t[1]; return r; endfunction
localparam logic [15:0] K1 = p::e(16'hc3a5, 8'shf0, 3'd3), K2 = p::e(16'h840, 8'sh35, 3'd5);
logic [15:0] x, y; logic signed [7:0] b, c; logic [2:0] n, m; logic seen;
always_ff @(posedge clk) begin seen <= 1; x <= 16'hc3a5; b <= 8'shf0; n <= 3'd3; y <= 16'h840; c <= 8'sh35; m <= 3'd5; end
assign o1 = K1, o2 = K2; assign e1 = seen && K1 != l(x, b, n), e2 = seen && K2 != l(y, c, m);
endmodule
