// Chip di prova del giro 25 (revisore gstack, BASSO): `undefineall in un ramo che non si prende: non vale, e il guscio
// non lo deve ripetere (con banco/prima_undefineall.sv prima: 20 cicli con tutti e due)
`define PIU 8'd1
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PIU;
endmodule
`ifdef MAI_X
`undefineall
`endif
