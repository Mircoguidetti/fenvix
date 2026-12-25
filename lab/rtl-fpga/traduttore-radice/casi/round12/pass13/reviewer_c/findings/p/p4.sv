module cell_(input clk, rst, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= q ^ d; endmodule
module p4(input clk, input [7:0] d, output [7:0] q);
 wire [7:0] n [401]; assign n[0]=d; assign q=n[400]; genvar i; generate for(i=0;i<400;i++) begin: g wire r = 1'b0; wire r2 = ~r; cell_ u(.clk, .rst(r), .d(n[i]), .q(n[i+1])); end endgenerate endmodule
