
module t72(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; function automatic logic [15:0] f(input logic [15:0] x); return {x[7:0], x[15:8]}; endfunction always_ff @(posedge clk) begin q = f(q); q = q + 1; if (c) q = f(a) ^ q; end assign y = q; assign e = q;
endmodule
