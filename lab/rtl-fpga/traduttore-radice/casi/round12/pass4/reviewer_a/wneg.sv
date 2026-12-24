module n1(input clk, input [3:0] d, output logic [3:0] c); wire [3:0] nx = c + d; always @(posedge clk) c = nx; endmodule
module n2(input clk, input [3:0] d, output logic [3:0] c, e); wire [3:0] nx = c + d; always @(posedge clk) begin e <= nx; c <= d; end endmodule
module n3(input clk, input [3:0] d, output logic [3:0] c, e); wire [3:0] nx = e + d; always @(posedge clk) begin c = d; e <= nx + c; end endmodule
