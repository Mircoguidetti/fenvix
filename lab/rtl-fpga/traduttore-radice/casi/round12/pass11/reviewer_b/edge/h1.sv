// top=t
module wideio #(parameter N=70)(input clk, input [N-1:0] d, input [6:0] i, j, output logic [N-1:0] q, output logic [31:0] w, output logic b); // barrel + slices across words
 logic [N-1:0] r; always_ff @(posedge clk) begin r<=d; if (i<N) r[i]<=~d[i]; q<=r>>>j; end assign w=r[33 -:32] ^ d[N-1 -:32]; assign b=r[j<N?j:0]; endmodule
module t(input clk, input [69:0] d, input [6:0] i,j, output [69:0] q, output [31:0] w, output b, output logic [99:0] s, output logic signed [67:0] m, output logic [66:0] dv, input signed [33:0] a, c);
 wideio u(.*); always_ff @(posedge clk) begin s<=s*3+{30'b0,d}; m<=a*c; dv<=d[66:0]/({60'b0,i}|1); end endmodule
