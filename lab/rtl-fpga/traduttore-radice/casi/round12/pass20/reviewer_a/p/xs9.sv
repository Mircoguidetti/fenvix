
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function integer lg(input integer v); begin v = v - 1; for (lg = 0; v > 0; lg = lg + 1) v = v >> 1; end endfunction localparam W = lg(100); wire [W-1:0] x = a; assign o = x + W; assign e = a[6:0] + 7;
endmodule
