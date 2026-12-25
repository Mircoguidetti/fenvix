//C clk=2
module case_267100745(input clk, input signed [62:0] a0, input signed [64:0] a1, input [16:0] a2, input [6:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic [31:0] y0, output logic [39:0] y1, output logic signed [7:0] y2, output logic [95:0] y3, output logic signed [39:0] y4, output logic signed [63:0] y5);
 logic [7:0] m [4]; always_ff @(posedge clk) m[i] <= 8'(a1);
 assign y0 = m[1];
 assign y1 = m[c];
 always_ff @(posedge clk) y2 = (&a2);
 assign y3 = (32'(((c&&d) + m[i])) | (signed'(a0) >>> 16));
 always_comb y4 = {32{1'((a3 > a1))}};
 assign y5 = ((((a3 == 63'd1) % 16'd7) / 8'sd5) % 3);
endmodule
