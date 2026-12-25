module c3m(input clk, input rst, input [3:0] a, output logic [3:0] q);
  wire arst = 1'b0;
  always_ff @(posedge clk or posedge arst) if (arst) q <= 0; else if (rst) q <= 1; else q <= q + a;
endmodule
module c3(input clk, input rst, input [3:0] a, output [15:0] q);
  genvar g; generate for (g=0;g<4;g++) begin: x c3m u(.clk, .rst, .a(a^g[3:0]), .q(q[4*g+:4])); end endgenerate
  logic [3:0] f; 
endmodule
