module t(input clk, input [7:0] a, output logic [7:0] y);
  wire [7:0] p0 = a ^ 8'h5a; 
  wire [7:0] p1 = (a + 8'd1) + (p0 ^ 8'h33);
  wire [7:0] p2 = ((a ^ 8'h5a) + 8'd2) + (p1 ^ 8'h33);
  always_ff @(posedge clk) y <= (a + 8'd3) + (p2 ^ 8'h33);
endmodule
