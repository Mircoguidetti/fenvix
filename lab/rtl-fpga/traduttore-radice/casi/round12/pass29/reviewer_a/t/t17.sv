// p[11:8] != {3'd0, b1} | always_ff @(posedge clk) o <= f(%s, %s, a[0]); en ? b : 8'd5
module t17(input clk, input [7:0] a, input [7:0] b, input [1:0] c, output logic [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z = 8'd5; wire [3:0] y; assign y=8; function automatic logic [7:0] f(input logic [7:0] p, input logic [3:0] q, input logic b1); f = 8'(p[11:8] != {3'd0, b1}); endfunction always_ff @(posedge clk) o <= f(en ? b : 8'd5, en ? c : 4'd8, a[0]);
endmodule
