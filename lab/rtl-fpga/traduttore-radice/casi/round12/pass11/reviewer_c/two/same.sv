// header
module wide(input clk, input [31:0] m, n, input [4:0] s, output logic [31:0] w); always_ff @(posedge clk) w <= (~32'(m != n)) >> s; endmodule




















module same(input clk, input signed [3:0] a, b, input signed [11:0] c, d, input [1:0] op, output logic signed [31:0] y, z, input [31:0] m, n, input [4:0] s, output logic [31:0] w);
  wide u(clk, m, n, s, w);
  unit #(4) small_one(.a(a), .b(b), .op(op), .y(y)); unit #(12) large_one(.a(c), .b(d), .op(op), .y(z));
endmodule
