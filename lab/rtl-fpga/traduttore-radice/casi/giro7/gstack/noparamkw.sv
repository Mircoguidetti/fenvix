module noparamkw_m #(P = '1, Q = 3)(input logic [7:0] a, output logic [15:0] y, z); assign y = {P, a}; assign z = P + a + Q; endmodule
module noparamkw(input logic clk, input logic [7:0] a, output logic [15:0] y, z, w, v, output logic zz);
  noparamkw_m u(a, y, z); noparamkw_m #(.P('1), .Q('1)) s(a, w, v);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
