module t_cp1(input clk, input [7:0] a, output logic [7:0] o); // comment holds assert
  // if (x) assert (y); else z
  always_ff @(posedge clk) o <= a; endmodule
