module fa3(input clk, input [7:0] a, b, output logic [7:0] y, output logic [2:0] z, output o, p);
 always_comb begin case (a) inside [8'd3:8'd9]: y = 1; 8'b1???_0000: y = b; {4'hf, 4'b??01}: y = 3; default: y = a; endcase end
 always_comb casex (b) 8'b1xxxxxxx: z = 7; 8'b01xxxxxx: z = 6; 8'bxx1xxxx1: z = 5; default: z = 0; endcase
 assign o = a ==? 8'b1x0x_11x1; assign p = (a[0] -> b[0]) & (a[1] <-> b[1]);
endmodule
