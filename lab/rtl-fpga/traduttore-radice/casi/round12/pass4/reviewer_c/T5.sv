module T5(input clk, input [3:0] a, input s, output [3:0] o, output logic q);
  logic [3:0] t;
  always @* begin t[1:0] = a[1:0]; if (s) begin t[3:2] = a[2:1]; q = a[0]; end else t[3:2] = {a[3],t[3]}; end
  assign o = t;
endmodule
