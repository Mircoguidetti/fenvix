module mE(input clk, input [3:0] we, input [3:0][1:0] wa, input [3:0][7:0] wd, input [1:0] ra, output [7:0] rd);
 logic [7:0] m [4]; // two generate levels, reads of other ports
 for (genvar i=0;i<2;i++) for (genvar j=0;j<2;j++) begin: g
  localparam int P = 3-(i*2+j);
  always_ff @(posedge clk) if (we[P] && !(we[(P+1)%4] && wa[P]==wa[(P+1)%4])) m[wa[P]] <= wd[P] ^ wd[(P+1)%4];
 end
 assign rd = m[ra];
endmodule
