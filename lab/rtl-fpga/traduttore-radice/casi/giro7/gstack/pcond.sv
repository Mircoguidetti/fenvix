module pcond(input logic clk, input logic [7:0] a, output logic [15:0] y, z, w, output logic zz);
  parameter W = 5; localparam P = (W > 4) ? '1 : '0; assign y = {P, a}; assign z = P + a; assign w = P ^ {a, a};
  always_ff @(posedge clk) zz <= ~zz;
endmodule
