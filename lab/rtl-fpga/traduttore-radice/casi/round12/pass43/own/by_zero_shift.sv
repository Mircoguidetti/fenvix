module m5(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = (({a[12:0], a[2:0]} | k33) << (16'h0 / 16'h0));
endmodule
module n1(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = ((a | k33) << (16'h0 / 16'h0));
endmodule
module n2(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = (({a[12:0], a[2:0]} | k33) << 0);
endmodule
module n3(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = (({a[12:0], a[2:0]} | 16'h1a3e) << (16'h0 / 16'h0));
endmodule
module n4(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = (({a[12:0], a[2:0]} ^ k33) + (16'h0 / 16'h0));
endmodule
module n5(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = ((a | k33) << (16'h1 / 16'h0));
endmodule
module n6(input clk, input [15:0] a, b, output logic [15:0] o);
 wire [15:0] k33; assign k33 = 16'h1a3e;
 assign o = ({k33, a} >> (16'h0 / 16'h0));
endmodule
