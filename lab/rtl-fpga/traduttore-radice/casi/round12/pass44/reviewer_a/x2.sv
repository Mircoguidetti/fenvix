module x2 #(parameter D=4, parameter LAT=0)(input clk, input [7:0] a, b, input [2:0] s, output logic [7:0] y, z, q, output logic p);
 wire [7:0] zero = '0; wire tie0 = 1'b0; wire [2:0] div = 3'd5;
 assign y = (D == 0) ? a : a / D; assign z = b != 0 ? (a / b) ^ zero : zero; assign q = (a % div) | {8{tie0}};
 always_comb casez ({s, tie0}) 4'b1??0: p = a[0]; 4'b01?0: p = b[1]; 4'b00?0: p = 1'b0; default: p = 1'bx; endcase
endmodule
