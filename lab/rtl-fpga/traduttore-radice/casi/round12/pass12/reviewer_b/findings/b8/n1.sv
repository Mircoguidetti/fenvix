//T n1
module n1(input clk, input [2:0] a, b, input [7:0] d, input s, output logic [7:0] y, z);
 logic [7:0] m[8]; logic [2:0] p; logic [7:0] v; logic [15:0] w[4];
 always @(posedge clk) p = a ^ b;
 always @(posedge clk) begin if (s) m[p] <= d; v = m[b]; end
 always @(posedge clk) begin if (!s) begin w[p[1:0]][7:0] <= d; w[a[1:0]][p +: 4] <= d; end end
 assign y = v ^ w[a[1:0]][7:0], z = m[a];
endmodule
