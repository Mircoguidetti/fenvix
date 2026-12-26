// 12 (p[q +: 8] >> 5) + a | always_ff @(posedge clk) o <= f(v, en ? 7'd9 : b[6:0]);
module s44(input clk, input [7:0] a, input [7:0] b, input [11:0] v, input [1:0] c, output logic [7:0] o);
  wire en; assign en = 1'b1; function automatic logic [7:0] f(input logic [11:0] p, input logic [6:0] q); f = 8'((p[q +: 8] >> 5) + a); endfunction always_ff @(posedge clk) o <= f(v, en ? 7'd9 : b[6:0]);
endmodule
