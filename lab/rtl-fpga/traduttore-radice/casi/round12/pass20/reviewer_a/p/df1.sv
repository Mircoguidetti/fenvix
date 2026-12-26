
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] x, input [7:0] y = K); return x + y; endfunction localparam K = 9; generate if (1) begin : g localparam K = 1; assign o = f(a); end endgenerate wire [7:0] z = a + 9; assign e = z;
endmodule
