//C clk=2
module b8(input clk, input [3:0] en, y, input [15:0] d, output logic [15:0] o, output logic [3:0] r);
 logic [15:0] g; for (genvar i=0;i<4;i++) always @(posedge clk) g[4*i+:4] = d[4*i+:4]; assign o=g; assign r=0;
endmodule
