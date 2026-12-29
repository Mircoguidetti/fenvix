module acc_mem(input logic clk,rst, input logic v, input logic [5:0] a, input logic signed [15:0] d, input logic clr, input logic [5:0] ra, output logic signed [31:0] q, output logic ovf);
 logic signed [31:0] m [64]; logic v1; logic [5:0] a1; logic signed [15:0] d1; logic signed [31:0] r, s; logic hit; logic signed [31:0] last;
 always_ff @(posedge clk) begin r <= m[a]; a1<=a; d1<=d; v1<= v&!rst; if (v1) begin m[a1] <= s[31:0]; last<=s; end hit <= v1 && a1==a; q <= m[ra]; end
 logic signed [32:0] x; assign x = 33'(hit?last:r) + 33'(d1); assign s = clr ? 32'(d1) : (x[32]^x[31]) ? {x[32],{31{~x[32]}}} : x[31:0]; assign ovf = x[32]^x[31];
endmodule
