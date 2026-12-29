module stream(input logic clk, input logic [63:0] d, input logic [1:0] m, output logic [63:0] q, output logic [31:0] r, output logic [7:0] p [4]);
  logic [63:0] a, b, c; assign a = {<<8{d}}; assign b = {<<{d}}; assign c = {<<16{d}}; 
  always_ff @(posedge clk) case (m) 0: q <= a; 1: q <= b; 2: q <= c; default: q <= {>>{d[31:0], d[63:32]}}; endcase
  always_comb begin {<<8{r}} = d[31:0]; end
  always_comb for (int i=0;i<4;i++) p[i] = {<<4{d[8*i+:8]}};
endmodule
