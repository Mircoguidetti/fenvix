module b8(input clk, input [7:0] a, output logic [7:0] y, z);
  wire [7:0] w = 8'd0 ; wire [7:0] u;
  assign u = 8'h3; logic [7:0] st = 8'd3; 
  always_ff @(posedge clk) begin y = w + st; st = st + a; z = u ^ st; end
endmodule
