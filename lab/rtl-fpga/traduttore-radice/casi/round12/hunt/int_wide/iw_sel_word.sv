module iw_sel_word(input clk, input we, input [1:0] a, input [7:0] d, input [63:0] k, output [31:0] q, output z);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [95:0] w = {k[63:24], 32'(m[0]) - 32'(m[1]), k[23:0]}; assign q = w[79:48]; assign z = ^w;
endmodule
