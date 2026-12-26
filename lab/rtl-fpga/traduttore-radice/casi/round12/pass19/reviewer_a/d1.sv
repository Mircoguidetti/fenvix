module t_cp(input clk, input a, input rst, output logic [3:0] n);
  initial n = 5; cover property (@(posedge clk) a) n <= n + 1;
endmodule
module t_cp2(input clk, input a, input rst, output logic [3:0] n);
  always @(posedge clk) if (rst) n <= 0; else cover (a) n <= n + 1;
endmodule
module t_pk(input clk, input [7:0] a, output [7:0] y);
  function automatic [7:0] f(input [7:0] x, input [7:0] k = 8'd3); return x + k; endfunction assign y = f(a) ^ f(.k(a), .x(1)) ^ f(a, );
endmodule
module inst(input [3:0] a, input signed [7:0] s, output [3:0] y, output signed [3:0] z); assign y = a + s[7:4]; assign z = s[3:0]; endmodule
