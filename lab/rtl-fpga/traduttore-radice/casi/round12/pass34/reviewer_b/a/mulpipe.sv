module t(input logic clk, input logic en, input logic signed [16:0] a, input logic signed [8:0] b, input logic [15:0] u, output logic signed [31:0] acc, output logic ov, output logic signed [15:0] rnd, output logic [47:0] mix);
 logic signed [25:0] p1,p2; logic signed [32:0] s; localparam signed [32:0] MX = 33'sh0_7fff_ffff, MN = -33'sh0_8000_0000;
 always_ff @(posedge clk) if(en) begin p1 <= a*b; p2 <= p1 >>> 2; end
 assign s = 33'(acc) + p2; always_ff @(posedge clk) begin ov <= 0; if (en) begin if (s > MX) begin acc <= MX[31:0]; ov<=1; end else if (s < MN) begin acc <= MN[31:0]; ov<=1; end else acc <= s[31:0]; end end
 assign rnd = 16'((p2 + (p2 < 0 ? -128 : 127)) / 256); always_comb mix = 48'(signed'(u)) * a + $unsigned(b) - (u >>> b[3:0]);
endmodule
