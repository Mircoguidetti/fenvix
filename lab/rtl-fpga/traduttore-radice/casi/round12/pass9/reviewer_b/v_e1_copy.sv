module sub_a(input logic [2:0] data, output logic [2:0] result);
  logic [2:0] driven, resolved;
  always_comb begin
    /* verilator unroll_disable */
    for (int i = 0; i < 3; ++i) begin result[i] = resolved[i]; driven[i] = data[i]; end
  end
  assign resolved = driven;
endmodule
module sub_b(input logic [2:0] data, output logic [2:0] result);
  logic [2:0] driven, resolved;
  always_comb begin
    /* verilator unroll_disable */
    for (int i = 0; i < 3; ++i) begin result[i] = resolved[i]; driven[i] = data[i]; end
  end
  assign resolved[2:1] = driven[2:1]; assign resolved[0] = driven[0];
endmodule
module t(input clk, input [2:0] d, output [2:0] a, b);
  sub_a u(d, a); sub_b v(d, b);
endmodule
