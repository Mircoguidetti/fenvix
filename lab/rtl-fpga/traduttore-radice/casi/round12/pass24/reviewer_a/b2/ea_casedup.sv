package p; function automatic logic [15:0] e(input logic [15:0] x, input logic signed [7:0] b, input logic [2:0] n); logic [15:0] r; r = 9; case (n) 3'd1, 3'd2: r = 1; 3'd2, 3'd3: r = 2; default: r = 3; endcase case (1'b1) n[0]: r = r + 10; n[1]: r = r + 20; endcase return r; endfunction endpackage
module ea_casedup(input clk, input [15:0] ix, input signed [7:0] ib, input [2:0] in_, output logic [15:0] o1, o2, output logic e1, e2);
function automatic logic [15:0] l(input logic [15:0] x, input logic signed [7:0] b, input logic [2:0] n); logic [15:0] r; r = 9; case (n) 3'd1, 3'd2: r = 1; 3'd2, 3'd3: r = 2; default: r = 3; endcase case (1'b1) n[0]: r = r + 10; n[1]: r = r + 20; endcase return r; endfunction
localparam logic [15:0] K1 = p::e(16'hc3a5, 8'shf0, 3'd3), K2 = p::e(16'h840, 8'sh35, 3'd5);
logic [15:0] x, y; logic signed [7:0] b, c; logic [2:0] n, m; logic seen;
always_ff @(posedge clk) begin seen <= 1; x <= 16'hc3a5; b <= 8'shf0; n <= 3'd3; y <= 16'h840; c <= 8'sh35; m <= 3'd5; end
assign o1 = K1, o2 = K2; assign e1 = seen && K1 != l(x, b, n), e2 = seen && K2 != l(y, c, m);
endmodule
