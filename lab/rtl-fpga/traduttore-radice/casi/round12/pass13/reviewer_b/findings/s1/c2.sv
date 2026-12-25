module c2s #(parameter N=4)(input [N-1:0] d, output [N-1:0] q); assign q = d; endmodule
module c2(input clk, input [3:0] a, output [15:0] o, output logic [3:0] r); wire [15:0] w; genvar g;
 generate for (g=0; g<4; g=g+1) begin: G if (g==0) assign w[3:0] = 4'd0; else if (g==1) c2s u(.d(4'd5), .q(w[7:4])); else assign w[4*g +: 4] = a + g; end endgenerate assign o = w;
 typedef struct packed {logic [3:0] h, l;} t; t s; assign s.h = 4'd3; assign s.l = a; always_ff @(posedge clk) r <= s.h ^ s.l; endmodule
