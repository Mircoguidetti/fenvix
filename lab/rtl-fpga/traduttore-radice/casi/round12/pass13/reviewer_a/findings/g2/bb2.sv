module bb2(input clk, input [2:0] a, input [31:0] d, output logic [31:0] y, output [7:0] q);
 logic [31:0] m [0:3]; logic [7:0] p; assign q = p;
 always_comb p[2:0] = a;
 always_comb p[7:3] = m[1][4:0];
 always_comb begin for (int i=0;i<4;i++) m[i] = d; if (d[0]) m[p[2:0]] = 5; end
 always_ff @(posedge clk) y <= m[a[1:0]];
endmodule
