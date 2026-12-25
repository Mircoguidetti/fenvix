module c_inside(input clk, input [7:0] a, b, output logic [2:0] o, output [3:0] f);
  always_comb case (a) inside [8'd3:8'd9]: o = 1; 8'b1?1?_0000: o = 2; [8'd200:8'hff]: o = 3; 8'd77: o = 4; default: o = 0; endcase
  assign f[0] = a inside {8'd1, [8'd5:8'd7], 8'b11??_??00}; assign f[1] = !(a inside {[b:8'hf0], 8'hff}); assign f[2] = a ==? 8'b1x0x_1zz0; assign f[3] = a !=? 8'b1111_xxxx;
endmodule
