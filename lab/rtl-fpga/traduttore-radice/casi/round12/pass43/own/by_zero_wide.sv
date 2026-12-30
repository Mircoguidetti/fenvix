module m1(input clk, input [69:0] a, b, output logic [69:0] o);
 wire [20:0] k8; assign k8 = 21'h1fffff; wire [48:0] k12; assign k12 = 49'h1000000000000;
 assign o = ({k8, 49'(k12)} >> (70'h1 / 4'h0));
endmodule
module m4(input clk, input [69:0] a, b, output logic [69:0] o);
 wire [69:0] k33; assign k33 = 70'h1a3e357a0e0af7630c;
 assign o = (({a[66:0], a[2:0]} | k33) << (70'h0 / 70'h0));
endmodule
module m5(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = (({a[12:0], a[2:0]} | k33) << (16'h0 / 16'h0));
endmodule
module m6(input clk, input [69:0] a, b, output logic [69:0] o);
 assign o = (a << (70'h0 / 70'h0));
endmodule
module m7(input clk, input [69:0] a, b, output logic [69:0] o);
 assign o = (a << (70'h1 / 4'h0));
endmodule
module m8(input clk, input [69:0] a, b, output logic [69:0] o);
 wire [69:0] k0; assign k0 = 70'h1a3e357a0e0af7630c;
 assign o = (k0 >> (70'h1 / 4'h0));
endmodule
module m9(input clk, input [69:0] a, b, output logic [69:0] o);
 wire [69:0] k6; wire signed [69:0] k7; wire signed [20:0] k8; wire [48:0] k12; assign k6=70'h3fffffffffffffffff; assign k7=k6; assign k8 = 21'h1fffff; assign k12 = 49'h1000000000000;
 assign o = (((k6 * k7) - {k8, 49'(k12)}) >> (70'h1 / 4'h0));
endmodule
