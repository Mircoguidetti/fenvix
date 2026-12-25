module c_mux_12(input clk, input signed [31:0] a, input signed [31:0] b, output logic [31:0] o);
 wire signed [31:0] w0 = a;
 wire signed [31:0] w1 = w0 + (w0 >>> 2);
 wire signed [31:0] w2 = w1 + (w1 >>> 3);
 wire signed [31:0] w3 = w2 + (w2 >>> 4);
 wire signed [31:0] w4 = w3 + (w3 >>> 5);
 wire signed [31:0] w5 = w4 + (w4 >>> 1);
 wire signed [31:0] w6 = w5 + (w5 >>> 2);
 wire signed [31:0] w7 = w6 + (w6 >>> 3);
 wire signed [31:0] w8 = w7 + (w7 >>> 4);
 wire signed [31:0] w9 = w8 + (w8 >>> 5);
 wire signed [31:0] w10 = w9 + (w9 >>> 1);
 wire signed [31:0] w11 = w10 + (w10 >>> 2);
 localparam E = 0; wire signed [31:0] u = w11 / b; assign o = E ? u : w11;
endmodule
