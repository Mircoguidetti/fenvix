//C clk=2
module b2(input clk, input [3:0] en, y, input [15:0] d, output logic [15:0] o);
 logic [15:0] g; for (genvar i=0;i<4;i++) always @(posedge clk) if (en[i]) g[4*i+:4] = d[4*i+:4]; assign o=g;
endmodule
