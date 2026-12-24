//C clk=2
module b7(input clk, input [3:0] en, y, input [15:0] d, output logic [15:0] o, output logic [3:0] r);
 logic [15:0] g; always @(posedge clk) if (en[0]) g[7:0] = d[7:0]; always @(posedge clk) if (en[1]) g[15:8] = d[15:8]; assign o=g; assign r=0;
endmodule
