//C clk=2
module case_278500208(input clk, input [47:0] a0, input signed [64:0] a1, input signed [6:0] a2, input [63:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic signed [31:0] y0, output logic [31:0] y1, output logic [0:0] y2, output logic signed [15:0] y3, output logic [31:0] y4, output logic signed [15:0] y5);
 logic signed [15:0] m [4]; always_ff @(posedge clk) m[i] <= 16'(a1);
 assign y0 = (c ? (^a3) : (40'((c&&d)) ^~ (m[i] % 32'd5)));
 always_comb y1 = (((~(a3 >= a1)) >>> i) / -3);
 always_comb y2 = {c, 32'($countones(a2))};
 always_comb y3 = (((~(|a0)) % 32'd5) <= (a1 < a1));
 always_ff @(posedge clk) y4 = ((signed'(a0) << 1) << i);
 always_comb y5 = ((~(m[c] / 8'sd5)) / 8'sd5);
endmodule
