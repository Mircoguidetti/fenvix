module t(input clk, input [2:0] a, output logic [2:0] o);
  localparam logic [2:0] ANY = 3'b1??;
  always_comb casez (a) ANY: o = 1; 3'b01?: o = 2; default: o = 3; endcase
endmodule
