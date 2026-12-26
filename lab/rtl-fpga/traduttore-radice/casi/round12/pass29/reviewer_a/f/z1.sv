module z1(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o);
  wire en; assign en = 1'b0;
  function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); f = p / p; endfunction
  always_comb o = f(en ? a : 8'd0, b);
endmodule
