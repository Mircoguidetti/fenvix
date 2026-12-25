module c_casez(input clk, input [7:0] a, output logic [3:0] o, output logic [3:0] p);
  always_comb begin casez (a) 8'b1???????: o = 7; 8'b01??_???1: o = 6; 8'b0000_zz00: o = 5; {4'b0, 4'b1?0?}: o = 4; default: o = a[3:0]; endcase
  casex (a) 8'bx1x1_0000: p = 1; 8'b0xxx_xxxx: p = 2; 8'h8z: p = 3; default: p = 4; endcase end
endmodule
